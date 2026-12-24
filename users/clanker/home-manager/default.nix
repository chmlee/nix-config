{ pkgs, ... }:
{
  home.username = "clanker";
  home.homeDirectory = "/home/clanker";
  home.stateVersion = "26.11";

  my.home.apps = {
    starship.enable = true;
    zsh.enable = true;
    neovim.enable = true;
    tmux.enable = true;
  };

  home.packages = with pkgs; [
    git
    lazygit
    ripgrep
  ];
}
