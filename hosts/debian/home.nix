{ config, pkgs, ... }:
{
  xdg.enable = true;
  programs.fish.enable = true;
  home.username = config.username;
  home.homeDirectory = "/home/${config.username}";
  home.stateVersion = "24.11"; # Please read the comment before changing.
  home.packages = with pkgs; [
    openssh
    lazydocker
    fastfetch
    fzf
    nh
    eza
    delta
    ripgrep
    rclone
    dust
    neovim
  ];
  userPackages = {
    k8s.enable = true;
    atuin.enable = true;
    secret.enable = true;
    starship = {
      enable = true;
      hideReadOnly = false;
    };
    zoxide.enable = true;
    git = {
      enable = true;
      lazygitClipboard = "osc52";
    };
    yazi = {
      enable = true;
      compact = true;
    };
  };
  programs.man.generateCaches = false;
  programs.home-manager.enable = true;
}
