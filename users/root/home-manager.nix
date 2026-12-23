{ config, lib, ... }:
let
  cfg = config.my.users.root;
in
{
  options.my.users.root.hm.enable = lib.mkEnableOption "Home Manager configuration for root";

  config = lib.mkIf (cfg.enable && cfg.hm.enable) {
    home-manager.users.root = {
      imports = [
        ./home.nix
      ];
    };
  };
}
