{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  cfg = config.my.home.apps.noctalia;
in
{
  # NOTE: `imports` cannot be placed inside `config = lib.mkIf ...`, so the
  # Noctalia Home Manager module is imported unconditionally. Importing it
  # only declares the `programs.noctalia.*` options; nothing is activated
  # unless `my.home.apps.noctalia.enable` is true.
  imports = [ inputs.noctalia.homeModules.default ];

  options.my.home.apps.noctalia = {
    enable = lib.mkEnableOption "Noctalia desktop shell";
  };

  config = lib.mkIf cfg.enable {
    programs.noctalia = {
      enable = true;
      systemd.enable = true;

      settings = {
        shell = {
          # Declarative install: never pop the first-run setup wizard.
          setup_wizard_enabled = false;

          # Niri integration: typing while in niri's overview opens the
          # launcher; it closes again when you leave the overview.
          niri_overview_type_to_launch_enabled = true;
        };

        theme = {
          mode = "dark"; # "dark" | "light" | "auto" (auto needs [location])
          builtin = "Noctalia"; # Catppuccin, Gruvbox, Nord, Tokyo-Night, ...
        };

        widget = {
          cpu = {
            type = "sysmon";
            stat = "cpu_usage"; # "75%"
            visualization = "gague"; # gauge (default) | graph | none
          };
          ram = {
            type = "sysmon";
            stat = "ram_used"; # "4.2 GiB" — or "ram_pct" for "26%"
          };
        };

        bar.main = {
          position = "top";
          start = [
            "launcher"
            "wallpaper"
            "workspaces"
          ];
          center = [ "clock" ];
          end = [
            "cpu"
            "ram"
            # "media"
            # "tray"
            # "notifications"
            # "clipboard"
            "network"
            "bluetooth"
            "volume"
            "brightness"
            "battery"
            "control-center"
            "session"
          ];
        };

        notification = {
          enable_daemon = true; # Noctalia IS your notification daemon
        };

        lockscreen = {
          enabled = true;
          # lock_before_suspend defaults to true: the session locks before
          # suspend / lid-close, so you don't need swayidle for that.
        };

        # Idle policy for a laptop: lock after 10 min, screen off at 11.
        idle = {
          behavior.lock = {
            enable = true;
            timeout = 600;
            action = "lock";
          };
          behavior.screen-off = {
            enable = true;
            timeout = 660;
            action = "screen_off";
          };
        };

        wallpaper = {
          enabled = false;
          directory = ""; # empty = ~/Pictures
        };
      };
    };
  };
}
