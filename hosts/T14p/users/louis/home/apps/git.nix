{ config, lib, ... }:
{
  config = lib.mkIf config.my.home.apps.git.enable {
    programs.git.settings.user = {
      name = "Louis Chih-Ming Lee";
      email = "louis@louisclee.com";
    };
  };
}
