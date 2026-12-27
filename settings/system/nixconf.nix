{
  lib,
  pkgs,
  config,
  inputs,
  ...
}:
{
  nix = {
    package = inputs.determinate-nix.packages.${pkgs.stdenv.hostPlatform.system}.default;
    channel.enable = false;
    registry.nixpkgs.flake = inputs.nixpkgs;
    settings = inputs.self.modules.nixCommon // {
      nix-path = lib.mkForce [ "nixpkgs=/etc/nix/inputs/nixpkgs" ];
      trusted-users = [ config.username ];
      eval-cores = 0;
      lazy-trees = true;
      extra-substituters = [ "https://install.determinate.systems" ];
      extra-trusted-public-keys = [ "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM=" ];
    };
    extraOptions = "!include ${config.sops.templates.nixconf-gh.path}";
    gc = {
      automatic = true;
    };
  };
  environment.etc."nix/inputs/nixpkgs".source = "${inputs.nixpkgs}";
}
