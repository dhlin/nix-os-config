{
  config,
  lib,
  pkgs,
  ...
}: {
  # Standalone Home Manager cannot set the login shell. NixOS and nix-darwin
  # set it in the system configuration. Warn when the login shell is not zsh,
  # because the shell aliases and the zsh configuration apply only in zsh.
  home.activation.checkLoginShell = lib.mkIf (!config.submoduleSupport.enable) (
    lib.hm.dag.entryAfter ["writeBoundary"] ''
      if [[ "''${SHELL##*/}" != zsh ]]; then
        warnEcho "Login shell is ''${SHELL:-unknown}, not zsh. Shell aliases and zsh configuration do not apply."
        warnEcho "To use zsh, add it to /etc/shells, then run: chsh -s \"\$(command -v zsh)\""
      fi
    ''
  );

  programs = {
    direnv.enable = true;

    fzf.enable = true;

    home-manager.enable = true;

    htop.enable = true;

    tmux = {
      enable = true;
      historyLimit = 5000;
      mouse = true;
      terminal = "xterm-256color";
    };

    vim = {
      enable = true;
      defaultEditor = true;
    };

    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };

    zsh = {
      enable = true;
      autosuggestion.enable = true;
      defaultKeymap = "emacs";
      initContent = ''
        bindkey \^U backward-kill-line
      '';
      plugins = [
        {
          name = "powerlevel10k";
          src = pkgs.zsh-powerlevel10k;
          file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
        }
        {
          name = "powerlevel10k-default";
          src = "${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/config";
          file = "p10k-lean.zsh";
        }
        {
          name = "powerlevel10k-config";
          src = ../../dotfiles;
          file = ".p10k.zsh";
        }
      ];
    };
  };
}
