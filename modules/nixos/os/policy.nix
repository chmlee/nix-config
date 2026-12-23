{ config, lib, ... }:
let
  cfg = config.my.os.policy;
in
{
  options.my.os.policy = {
    enable = lib.mkEnableOption "explicit nixpkgs and binary-cache policy";

    allowUnfree = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Allow unfree packages in nixpkgs.";
    };

    permittedInsecurePackages = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Explicit exceptions for packages marked as insecure.";
    };

    extraSubstituters = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Additional binary cache substituters.";
    };

    extraTrustedPublicKeys = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Public keys trusted for additional binary caches.";
    };
  };

  config = lib.mkIf cfg.enable {
    nix.settings = {
      extra-substituters = cfg.extraSubstituters;
      extra-trusted-public-keys = cfg.extraTrustedPublicKeys;
    };

    nixpkgs.config = {
      allowUnfree = cfg.allowUnfree;
      permittedInsecurePackages = cfg.permittedInsecurePackages;
    };
  };
}
