{ ... }:
let
  osDevice = "/dev/disk/by-id/nvme-WDBRPG0010BNC-WRSN_21034A800817";
  dataDevice = "/dev/disk/by-id/nvme-UMIS_RPJYJ1T24MML1AWQ_SS1D71533X1RC53B20DD";
in
{
  my.infra.disko.btrfs = {
    enable = true;
    topology = "dual-disk";

    disks = {
      os = {
        device = osDevice;
        encrypted = true;
        # luksName = "crypted-os";
      };

      data = {
        device = dataDevice;
        encrypted = true;
        # luksName = "crypted-data";
      };
    };

    filesystems = {
      os = {
        disk = "os";
        subvolumes = [
          "root"
          "nix"
        ];
      };

      data = {
        disk = "data";
        subvolumes = [
          "persist"
          "data"
          "postgresql"
        ];
      };
    };
  };
}
