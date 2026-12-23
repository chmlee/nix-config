{ config, lib, ... }:
let
  cfg = config.my.users.louis;
in
{
  options.my.users.louis.hm.enable = lib.mkEnableOption "Home Manager configuration for louis";

  config = lib.mkIf (cfg.enable && cfg.hm.enable) {
    home-manager.users.louis = {
      imports = [
        ./home.nix
      ];
    };
  };
}
