# hosts/solaria/configuration.nix
# Guest configuration for the Solaria MicroVM.
# Boots with: nix run .#nixosConfigurations.solaria.config.microvm.run
{ config, lib, ... }:
{
  microvm = {

    vcpu = 2;
    mem = 512;
    hypervisor = "qemu";

    volumes = [
      {
        image = "/home/louis/vm/solaria/data.img"; # outside /etc/nixos
        size = 2048; # MiB
        autoCreate = true;
      }
    ];

    # User-mode networking, no root privileges needed on host
    interfaces = [
      {
        type = "user";
        id = "eth0";
        mac = "02:00:00:00:00:01";
      }
    ];

    # Forward host port 2222 -> guest port 22
    forwardPorts = [
      {
        host.port = 2222;
        guest.port = 22;
        proto = "tcp";
      }
    ];

    # Needed if you want `nixos-rebuild switch` to work inside the VM
    # writableStoreOverlay = true;
  };

  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "yes";
  };

  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE8hnz1WkRNCBybhR+FKJfxt/bxaMeqivBGSz55rIRr7 louis@T14p"
  ];

  my.services = {
    librechat.enable = true;
  };

  my.infra = {
    sops = {
      enable = true;
      defaultSopsFile = ../../secrets.yaml;
      ageKeyFile = "/persist/sops/key.txt";
    };
  };

  system.stateVersion = "26.05";

  fileSystems."/var/lib/solaria" = {
   device = "/dev/vda";
    fsType = "ext4";
    autoFormat = true; # formats the new volume on first boot
  };

}
