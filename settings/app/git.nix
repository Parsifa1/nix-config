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

  programs.lazygit = {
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
    };
  };
}
