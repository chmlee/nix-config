{ ... }:
{
  imports = [
    ./git.nix
    ./ssh.nix
  ];

  my.home.apps = {
    starship.enable = true;
    zsh.enable = true;
    neovim.enable = true;
    ssh.enable = true;
    git.enable = true;
    zellij.enable = true;
    tmux.enable = true;

    firefox.enable = true;
    sway.enable = true;
    foot.enable = true;
    niri.enable = true;
    kitty.enable = true;
    vscode.enable = true;
    pi-coding-agent.enable = true;
    noctalia.enable = true;

    zotero.enable = true;
    thunderbird.enable = true;
  };
}
