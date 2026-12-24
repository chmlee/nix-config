{ lib, ... }:
{
  options.my.home.infra.persistence = {
    enable = lib.mkEnableOption "Home Manager persistence";

    path = lib.mkOption {
      type = lib.types.str;
      description = ''
        Absolute path of the persistent filesystem. Required when persistence
        is enabled and consumed by the host-local Impermanence integration.
      '';
      example = "/persist";
    };

    directories = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Directories contributed by applications and host-local configuration.";
    };

    files = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Files contributed by applications and host-local configuration.";
    };
  };
}
