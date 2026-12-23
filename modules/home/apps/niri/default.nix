{ config, lib, ... }:
let
  cfg = config.my.home.apps.niri;
in
{
  options.my.home.apps.niri = {
    enable = lib.mkEnableOption "Niri compositor configuration";
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile."niri/config.kdl".source = ./config.kdl;
  };
}
