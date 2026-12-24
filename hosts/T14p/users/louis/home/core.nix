{ pkgs, ... }:
{
  my.home.infra.sops.enable = true;

  home.sessionVariables = {
    SOPS_AGE_KEY_FILE = "/persist/sops/key.txt";
  };

  home.packages = with pkgs; [
    file
    jq
    smassh
    vial
    entr
    inetutils
    lazygit
    gzip
    unzip
    btop
  ];
}
