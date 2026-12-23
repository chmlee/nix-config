{ ... }:
{
  imports = [
    ./home/core.nix
    ./home/dev.nix
    ./home/desktop.nix
    ./home/personal.nix
    ./home/spss.nix
    ./home/persistence.nix
  ];

  home.username = "louis";
  home.homeDirectory = "/home/louis";
  home.stateVersion = "25.11";
}
