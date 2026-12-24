{ ... }:
{
  imports = [
    ./apps
    ./core.nix
    ./dev.nix
    ./desktop.nix
    ./personal.nix
    ./spss.nix
    ./persistence.nix
  ];

  home.username = "louis";
  home.homeDirectory = "/home/louis";
  home.stateVersion = "25.11";
}
