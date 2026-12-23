{ pkgs, ... }:
{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_6_12;
  boot.loader.systemd-boot.memtest86.enable = true;

  boot.kernel.sysctl."kernel.sysrq" = 1;
  boot.kernelParams = [ "i915.enable_psr=0" ];
}
