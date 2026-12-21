{ cfg, pkgs, ... }:
let
  copyToClipboardCmd =
    if (cfg.lazygitClipboard or "native") == "osc52" then
      ''printf '\033]52;c;%s\a' "$(printf '%s' {{text}} | base64 -w 0)" > /dev/tty''
    else
      "";
in
{
  programs = {
    git = {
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
        commit.gpgsign = cfg.gpgSign or true;
      };
      ignores = [ ".DS_Store" ];
    };
    lazygit = {
      enable = true;
      settings = {
        notARepository = "skip";
        gui = {
          nerdFontsVersion = "3";
          customIcons.extensions = {
            ".http" = {
              icon = "󰌷";
              color = "#f7a182";
            };
          };
        };
        git.diffRenderers = [
          {
            command = "delta --dark --paging=never";
            colorArg = "always";
          }
        ];
        git.overrideGpg = true;
        customCommands = [
          {
            key = "P";
            loadingText = "pushing";
            context = "remoteBranches";
            description = "Push to remote branch";
            prompts = [
              {
                type = "menu";
                title = "How to push?";
                options = [
                  { value = "push"; }
                  { value = "push --force-with-lease"; }
                  { value = "push --force"; }
                ];
              }
            ];
            command = "git {{index .PromptResponses 0}} {{.SelectedRemote.Name}} {{.SelectedRemoteBranch.Name}}";
          }
          {
            key = "p";
            loadingText = "pulling";
            context = "remoteBranches";
            description = "Pull from remote branch";
            command = "git pull {{.SelectedRemote.Name}} {{.SelectedRemoteBranch.Name}}";
          }
        ];
        os = {
          inherit copyToClipboardCmd;
          readFromClipboardCmd = cfg.lazygitClipboardRead or "";
        };
      };
    };
  };

}
