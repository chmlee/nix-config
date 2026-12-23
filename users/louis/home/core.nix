{ pkgs, ... }:
{
  my.home.apps = {
    starship.enable = true;
    zsh.enable = true;
    neovim.enable = true;
    ssh = {
      enable = true;
      liacsUsername = "s4888065";
    };
    git.enable = true;
    zellij.enable = true;
    tmux.enable = true;
  };

  my.home.sops.enable = true;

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

  programs.zsh = {
    enable = true;
  };

  services.ssh-agent.enable = true;
}
