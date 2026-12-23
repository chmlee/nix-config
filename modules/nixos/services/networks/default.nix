{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.services.network;
in
{
  imports = [
    ./leiden.nix
  ];

  options.my.services.network = {
    enable = lib.mkEnableOption "NetworkManager and core network settings";

    openSSH = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable the OpenSSH server.";
    };

    reloadNetworkManager = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Reload NetworkManager connections during activation.";
    };

    nat = {
      enable = lib.mkEnableOption "NAT for internal interfaces";

      externalInterface = lib.mkOption {
        type = lib.types.str;
        description = "External interface used for NAT.";
      };

      internalInterfaces = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Internal interfaces whose traffic is forwarded through NAT.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    networking.networkmanager.enable = true;
    networking.firewall.enable = true;

    networking.nat = lib.mkIf cfg.nat.enable {
      enable = true;
      externalInterface = cfg.nat.externalInterface;
      internalInterfaces = cfg.nat.internalInterfaces;
    };

    programs.mtr.enable = true;
    services.openssh.enable = cfg.openSSH;

    system.activationScripts.nm-reload = lib.mkIf cfg.reloadNetworkManager {
      text = ''
        ${pkgs.networkmanager}/bin/nmcli connection reload || true
      '';
      deps = [ ];
    };
  };
}
