{ cfg, pkgs, ... }:
{
  programs.git = {
    enable = true;
    package = pkgs.git;
    signing.format = "ssh";
    settings = {
      user = {
        name = "Parsifa1";
        email = "li.aldric@gmail.com";
        signingkey = "~/.ssh/id_rsa.pub";
      };
      core.editor = "nvim";
      credential.helper = cfg.credentialHelper or "store --file $HOME/.config/git/credentials";
      # close gpgsign on server
      commit.gpgsign = cfg.gpgSign or true;
    };
    ignores = [ ".DS_Store" ];
  };
}
