{
  pkgs,
  config,
  self,
  ...
}:
let
  osDevice = "/dev/disk/by-id/nvme-WDBRPG0010BNC-WRSN_21034A800817";
  dataDevice = "/dev/disk/by-id/nvme-UMIS_RPJYJ1T24MML1AWQ_SS1D71533X1RC53B20DD";
in
{
  imports = [
    ./impermanence.nix
    ./hardware.nix
  ];

  environment.systemPackages = [
    self.packages.x86_64-linux.solaria-rebuild
    self.packages.x86_64-linux.solaria-boot
    pkgs.xwayland-satellite
  ];

  my.os = {
    core.enable = true;
    fonts.enable = true;

    virt = {
      enable = true;
      users = [ "louis" ];
    };
  };

  my.infra = {
    sops = {
      enable = true;
      defaultSopsFile = ../../secrets.yaml;
      ageKeyFile = "/persist/sops/key.txt";
    };
  };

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

  my.services = {
    network = {
      enable = true;
      leiden.enable = true;
    };

    keyd.enable = true;
    audio.enable = true;
    wacom.enable = true;
    mullvad.enable = true;
    librechat.enable = false;
  };

  users.mutableUsers = false;

  my.users = {
    louis = {
      enable = true;
      hm.enable = true;
    };
    root = {
      enable = true;
      hm.enable = true;
    };
  };

  networking.hostName = "T14p";

  # programs.sway = {
  #   enable = true;
  # };
  programs.niri.enable = true;
  # services.desktopManager.cosmic = {
  #   enable = true;
  # };

  programs.wshowkeys.enable = true;
  services.displayManager.gdm.enable = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
  };
  programs.gamescope.enable = true;

  # environment.systemPackages = [ pkgs. ];
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  zramSwap.enable = true;
  zramSwap.memoryPercent = 50;

  services.earlyoom.enable = true;

  # # Use a more stable kernel (e.g., LTS 6.1)
  boot.kernelPackages = pkgs.linuxPackages_6_12;
  boot.loader.systemd-boot.memtest86.enable = true;

  # # Ensure Intel media driver is included
  # hardware.graphics.extraPackages = with pkgs; [
  #   intel-media-driver
  #   libva-utils
  #   intel-vaapi-driver
  # ];
  #
  # hardware.cpu.intel.updateMicrocode = true;
  # powerManagement.enable = false;
  #
  # # Enable redistributable firmware (for microcode)
  # hardware.enableRedistributableFirmware = true;
  #

  boot.kernel.sysctl."kernel.sysrq" = 1;
  boot.kernelParams = [ "i915.enable_psr=0" ];

  system.stateVersion = "25.11";
}
