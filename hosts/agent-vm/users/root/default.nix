{
  config,
  lib,
  ...
}:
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

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      users.users.root = { };
    })

    (lib.mkIf cfg.enable {
      home-manager.users.root = {
        imports = [
          ./home
        ];
      };
    })
  ];
}
