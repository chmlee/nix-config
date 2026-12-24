{ pkgs, ... }:
{
  imports = [ ./apps ];

  home.username = "clanker";
  home.homeDirectory = "/home/clanker";
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    git
    lazygit
    ripgrep
  ];
}
