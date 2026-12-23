{ config, lib, ... }:

let
  cfg = config.my.users.root;
in
{
  options.my.users.root = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "the root user account";
    };
  };

  config = lib.mkIf cfg.enable {

    users.users.root = {
    };
  };
}
