{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.apps.thunderbird;
in
{
  options.my.home.apps.thunderbird = {
    enable = lib.mkEnableOption "Mozilla Thunderbird mail client";
  };

  config = lib.mkIf cfg.enable {
    programs.thunderbird = {
      enable = true;

      profiles.default = {
        isDefault = true;

        settings = {
          # nixpkgs owns the version, so Thunderbird's own updater is noise
          "app.update.auto" = false;
          # No telemetry / first-run landing pages
          "toolkit.telemetry.enabled" = false;
          "datareporting.policy.dataSubmissionEnabled" = false;
          "mailnews.start_page.enabled" = false;
          "browser.display.use_system_colors" = true;
        };
      };
    };

    # Root filesystem is impermanent (see hosts/T14p/nixos/impermanence.nix), so the
    # whole profile dir -- config, settings and the local mail store -- has to
    # live on /persist or it disappears on reboot.
    # home.persistence."/persist".directories = [
    #   ".thunderbird"
    # ];
  };
}
