{ ... }:
{
  imports = [
    ./users.nix
    ../../modules/nixos/vm/storage.nix
  ];

  networking.hostName = "agent-vm";

  my.os.policy = {
    enable = true;
    allowUnfree = true;
  };

  microvm.hypervisor = "qemu";

  my.vm.storage = {
    enable = true;
    users = [ "clanker" ];
  };

  system.stateVersion = "26.11";
}
