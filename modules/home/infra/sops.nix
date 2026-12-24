{
  config,
  lib,
  ...
}:

let
  cfg = config.my.home.infra.sops;
in
{
  options.my.home.infra.sops = {
    enable = lib.mkEnableOption "sops-nix in userland (decrypts as this user)";

    ageKeyFile = lib.mkOption {
      type = lib.types.str;
      default = "/persist/sops/key.txt";
      description = ''
        age key used to decrypt secrets. Must be readable by this user,
        otherwise the sops-nix user service fails at login.
      '';
    };

    defaultSopsFile = lib.mkOption {
      type = lib.types.path;
      default = ../../../secrets.yaml;
      description = "Default sops file for all user-level secrets.";
    };
  };

  config = lib.mkIf cfg.enable {
    sops.age.keyFile = cfg.ageKeyFile;
    sops.defaultSopsFile = cfg.defaultSopsFile;
  };
}
