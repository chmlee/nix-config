{ ... }:
{
  imports = [ ../users ];

  networking.hostName = "agent-vm";

  my.os.policy = {
    enable = true;
    allowUnfree = true;
  };

  microvm.hypervisor = "qemu";

  my.infra.microvm.storage = {
    enable = true;
    users = [ "clanker" ];
  };

  system.stateVersion = "26.11";
}
