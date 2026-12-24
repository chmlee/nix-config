{
  config,
  lib,
  ...
}:
let
  cfg = config.my.infra.microvm.storage;
  dataRoot = "/var/lib/agent-vm";
  instance = baseNameOf cfg.directory;
in
{
  options.my.infra.microvm.storage = {
    enable = lib.mkEnableOption "two-volume agent VM storage";

    directory = lib.mkOption {
      type = lib.types.str;
      default = "./.microvms/${config.networking.hostName}";
      defaultText = lib.literalExpression ''"./.microvms/''${config.networking.hostName}"'';
      description = "Host directory for disk images, relative to the launch directory unless absolute.";
      example = "./.microvms/agent-vm";
    };

    storeOverlaySize = lib.mkOption {
      type = lib.types.ints.positive;
      default = 8192;
      description = "Writable Nix store overlay size in MiB.";
    };

    dataSize = lib.mkOption {
      type = lib.types.ints.positive;
      default = 20480;
      description = "Persistent data volume size in MiB.";
    };

    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Users whose home directories persist on the data volume.";
      example = [ "clanker" ];
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.directory != "";
        message = "my.infra.microvm.storage.directory must name a unique host directory for this VM.";
      }
    ];

    microvm = {
      storeOnDisk = true;
      writableStoreOverlay = "/.rw-store";
      preStart = "mkdir -p ${cfg.directory}";

      volumes = [
        {
          image = "${cfg.directory}/store-overlay.img";
          mountPoint = "/.rw-store";
          size = cfg.storeOverlaySize;
          label = "store-${instance}";
          fsType = "ext4";
        }
        {
          image = "${cfg.directory}/data.img";
          mountPoint = dataRoot;
          size = cfg.dataSize;
          label = "data-${instance}";
          fsType = "ext4";
        }
      ];
    };

    systemd.tmpfiles.rules =
      [
        "d ${dataRoot} 0755 root root -"
        "d ${dataRoot}/home 0755 root root -"
      ]
      ++ map (user: "d ${dataRoot}/home/${user} 0750 ${user} users -") cfg.users
      ++ map (user: "L+ /home/${user} - - - - ${dataRoot}/home/${user}") cfg.users;
  };
}
