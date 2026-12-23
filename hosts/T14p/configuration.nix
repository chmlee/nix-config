{ ... }:
{
  imports = [
    ./impermanence.nix
    ./hardware.nix
    ./disk.nix
    ./boot.nix
    ./workstation.nix
  ];

  my.os.policy = {
    enable = true;
    allowUnfree = true;

    # Zotero currently depends on a Firefox ESR release marked as insecure.
    # Revisit this exception when nixpkgs moves Zotero to a supported ESR.
    permittedInsecurePackages = [
      "firefox-esr-140-bin-unwrapped-140.17.0esr"
    ];
    extraSubstituters = [ "https://pi.cachix.org" ];
    extraTrustedPublicKeys = [
      "pi.cachix.org-1:lGeoGJaZ5ZDabuRzkcD5EBTNnDM4HJ1vqeOxlWk1Flk="
    ];
  };

  time.timeZone = "Europe/Amsterdam";

  my.infra = {
    sops = {
      enable = true;
      defaultSopsFile = ../../secrets.yaml;
      ageKeyFile = "/persist/sops/key.txt";
    };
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

  system.stateVersion = "25.11";
}
