{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.users.clanker;
in
{
  options.my.users.clanker = {
    enable = lib.mkEnableOption "the clanker user account";

    initialPassword = lib.mkOption {
      type = lib.types.str;
      default = "roger roger";
      description = "Initial password for the disposable agent VM console.";
    };

    hm.enable = lib.mkEnableOption "Home Manager configuration for clanker";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      users.users.clanker = {
        isNormalUser = true;
        description = "Clanker coding-agent user";
        initialPassword = cfg.initialPassword;
        shell = pkgs.zsh;
      };

      programs.zsh.enable = true;
    })

    (lib.mkIf (cfg.enable && cfg.hm.enable) {
      home-manager.users.clanker = {
        imports = [
          ./home-manager
        ];
      };
    })
  ];
}
