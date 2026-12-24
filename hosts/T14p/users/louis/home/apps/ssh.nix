{ config, lib, ... }:
{
  config = lib.mkIf config.my.home.apps.ssh.enable {
    programs.ssh.extraConfig = ''
      Host idl2026
        HostName dm009a.student.liacs.nl
        User s4888065
        ProxyJump s4888065@ssh.liacs.nl
    '';

    services.ssh-agent.enable = true;
  };
}
