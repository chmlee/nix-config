{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.apps.tmux;
in
{
  # NOTE: tmux is part of Home Manager's built-in module set, so unlike
  # noctalia.nix/niri.nix there is no flake module to import here.
  options.my.home.apps.tmux = {
    enable = lib.mkEnableOption "tmux terminal multiplexer";
  };

  config = lib.mkIf cfg.enable {
    programs.tmux = {
      enable = true;

      # Ctrl-Space as the only prefix (pairs well with caps-as-ctrl and
      # the nvim Space leader). Home Manager sets the prefix and its
      # send-prefix binding for us.
      # prefix = "C-Space";

      # vi-style copy mode and navigation
      keyMode = "vi";

      # Near-zero escape delay: no lag in vim when pressing Esc
      escapeTime = 10;

      # Bigger scrollback
      historyLimit = 50000;

      # Mouse support: scroll, select pane, resize panes
      mouse = true;

      # Seamless pane navigation with neovim splits (Ctrl-hjkl works in both)
      plugins = [ pkgs.tmuxPlugins.vim-tmux-navigator ];

      extraConfig = ''
        # True color passthrough for neovim colorschemes (Catppuccin etc.)
        set -ga terminal-overrides ",*:Tc"

        # Yank from copy mode straight to the system clipboard (OSC52;
        # also works when tmux runs on a remote host over SSH)
        set -g set-clipboard on
        # Number windows and panes from 1 (so 1..9 map to the keyboard row)
        set -g base-index 1
        setw -g pane-base-index 1
        set -g renumber-windows on

        # Report focus to programs (vim autoread etc.)
        set -g focus-events on

        # Let escape sequences through (image.nvim's kitty backend needs
        # this to render images inside tmux; requires tmux >= 3.3)
        set -g allow-passthrough on

        # Keep $SHELL as the default command so Nix-managed user shells work
        set -g default-command "$SHELL --login"
      '';
    };
  };
}
