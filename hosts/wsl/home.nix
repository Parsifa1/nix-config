{ config, pkgs, ... }:
let
  packages = with pkgs; [
    nixfmt-rs
    # fastfetch
    onefetch
    tokei
    ripgrep
    eza
    bat
    nh
    sops
    xxd
    fzf
    fd
    jq
    silicon
    just
    which
    tree
    btop
    dust
    duf
    comma
    rclone
    # wezterm
    typst
    pandoc
    exiftool
    ssh-to-age
    adwaita-icon-theme
    git-credential-manager
    nix-output-monitor
    nerd-font-patcher
    ghostscript
    cloudtide.distrobox
    koka
    # tectonic
  ];
in
{
  userPackages = {
    fhs.enable = true;
    k8s.enable = true;
    atuin.enable = true;
    agent.enable = true;
    secret.enable = true;
    direnv.enable = true;
    git = {
      enable = true;
      lazygitClipboard = "osc52";
      lazygitClipboardRead = "win32yank.exe -o";
    };
    zellij.enable = true;
    neovim.enable = true;
    emacs.enable = true;
    ssh = {
      enable = true;
      package = pkgs.openssh;
    };
    starship.enable = true;
    yazi.enable = true;
    zoxide.enable = true;
    ghostty.enable = true;
    fastfetch.enable = true;
    syncthing.enable = true;
    lang = {
      rust.enable = true;
      clang.enable = true;
      golang.enable = true;
      python.enable = true;
      haskell.enable = true;
      frontend.enable = true;
      latex.enable = true;
    };
  };

  programs.rex.terminfo = false;
  services.rex = {
    enable = true;
    tailscale = {
      enable = true;
      hostname = "wsl-rex";
    };
    package = config.programs.rex.package.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.makeWrapper ];
      postFixup = (old.postFixup or "") + ''
        wrapProgram "$out/bin/rex-net-tailscale" --set HTTPS_PROXY http://127.0.0.1:7890
      '';
    });
  };
  systemd.user.services.rex.Service.ExecStartPost =
    "${config.services.rex.package}/bin/rex --autostart=false server tailscale on --outbound";

  xdg.enable = true;
  home = {
    packages = packages;
    username = config.username;
    homeDirectory = "/home/${config.username}";
  };

  gtk = {
    gtk2 = {
      configLocation = "${config.home.homeDirectory}/.config/gtk-2.0/gtkrc";
    };
    enable = true;
    gtk4.theme = config.gtk.theme;
    theme = {
      name = "WhiteSur-Dark";
      package = pkgs.whitesur-gtk-theme;
    };
    cursorTheme = {
      name = "Bibata-Modern-Classic";
      package = pkgs.bibata-cursors;
    };
  };

  dconf = {
    enable = true;
    settings = {
      "org/gnome/desktop/interface" = {
        cursor-theme = "Bibata-Modern-Classic";
        gtk-theme = "WhiteSur-Dark";
        font-name = "Noto Sans CJK SC 14";
        document-font-name = "Noto Sans CJK SC 14";
        monospace-font-name = "IosevkaCloudtide Nerd Font 14";
      };
    };
  };

  programs.man.generateCaches = false;
  programs.home-manager.enable = true;
  home.stateVersion = "24.05";

  imports = [ ./shell.nix ];
}
