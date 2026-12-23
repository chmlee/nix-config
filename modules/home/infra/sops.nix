{
  config,
  lib,
  inputs,
  ...
}:

let
  cfg = config.my.home.sops;
in
{
  # Imported unconditionally: sops-nix's Home Manager module is inert until at
  # least one secret is declared (its config is gated on `sops.secrets != {}`),
  # so enabling this option is what makes `sops.secrets`/`sops.templates`
  # usable in the other modules/home files.
  imports = [ inputs.sops-nix.homeManagerModules.sops ];

  options.my.home.sops = {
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
