{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    xwayland-satellite
    acpi
    libinput
    wdisplays
    wl-mirror
  ];

  my.os = {
    core.enable = true;
    fonts.enable = true;
    nixosConfigPermission.enable = true;

    virt = {
      enable = true;
      users = [ "louis" ];

      persistence = {
        enable = true;
        path = "/persist";
      };
    };
  };

  my.services = {
    network = {
      enable = true;
      openSSH = true;
      reloadNetworkManager = true;
      leiden.enable = true;

      nat = {
        enable = true;
        externalInterface = "wlp0s20f3";
        internalInterfaces = [ "ve-librechat" ];
      };
    };

    keyd.enable = true;
    audio.enable = true;
    wacom.enable = true;
    mullvad.enable = true;
    librechat.enable = false;
  };

  programs.niri.enable = true;

  programs.wshowkeys.enable = true;
  services.displayManager.gdm.enable = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
  };
  programs.gamescope.enable = true;

  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  zramSwap.enable = true;
  zramSwap.memoryPercent = 50;

  services.earlyoom.enable = true;
}
