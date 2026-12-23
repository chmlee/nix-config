{ config, lib, ... }:
let
  cfg = config.my.os.nixosConfigPermission;
in
{
  options.my.os.nixosConfigPermission = {
    enable = lib.mkEnableOption "shared write access to /etc/nixos";
  };

  config = lib.mkIf cfg.enable {
    users.groups.nixos-config = { };

    systemd.tmpfiles.rules = [
      "d /etc/nixos 2775 root nixos-config - -"
      "Z /etc/nixos 2775 root nixos-config - -"
    ];

    programs.git = {
      config = {
        safe.directory = [ "/etc/nixos" ];
      };
    };
  };
}
