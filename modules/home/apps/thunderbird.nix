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

    # To retain the whole profile when persistence is enabled, contribute:
    # my.home.infra.persistence.directories = lib.mkIf config.my.home.infra.persistence.enable [
    #   ".thunderbird"
    # ];
  };
}
