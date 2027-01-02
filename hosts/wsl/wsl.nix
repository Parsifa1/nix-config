{ config, pkgs, ... }:
let
  pwsh = ''exec -a $0 /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe "$@"'';
  mihomoGuid = "9e6fe1da-841b-ee9d-1002-5210fb95904a";
in
{
  wsl = {
    enable = true;
    defaultUser = config.username;
    startMenuLaunchers = true;
    useWindowsDriver = true;
    wslConf = {
      interop.appendWindowsPath = false;
      network.generateHosts = false;
    };
  };
  environment.systemPackages = with pkgs; [
    (pkgs.writeShellScriptBin "powershell.exe" pwsh)
    (pkgs.writeShellScriptBin "nvidia-smi" "/run/opengl-driver/lib/nvidia-smi")
    (pkgs.writeShellScriptBin "explorer.exe" "wslview $@")
    (pkgs.writeShellScriptBin "xdg-open" "wslview $@")
    cloudtide.win32yank
    cloudtide.wslu
  ];
  networking.hostName = "wsl";
  networking.useDHCP = false;
  services.resolved.enable = false;
  systemd.network = {
    enable = true;
    wait-online.enable = false;
    config.networkConfig.ManageForeignRoutingPolicyRules = false;
    networks."10-mihomo" = {
      matchConfig.Property = "DEVPATH=*/${mihomoGuid}/net/*";
      # WSL configures the mirrored interface's addresses and default routes.
      networkConfig = {
        KeepConfiguration = true;
        LinkLocalAddressing = false;
      };
      routes = [
        {
          Destination = "fdfe:dcba:9876::/64";
          Gateway = "fdfe:dcba:9876::2";
          GatewayOnLink = true;
        }
      ];
    };
  };
}
