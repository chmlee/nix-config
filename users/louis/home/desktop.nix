{ config, pkgs, ... }:
{
  home.pointerCursor = {
    enable = true;
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
    x11 = {
      enable = true;
      defaultCursor = "Adwaita";
    };
  };

  my.home.apps = {
    firefox.enable = true;
    sway.enable = true;
    foot.enable = true;
    niri.enable = true;
    kitty.enable = true;
    vscode.enable = true;
    pi-coding-agent.enable = true;
    noctalia.enable = true;
  };

  home.packages = with pkgs; [
    hyfetch
    ranger
    poppler-utils
    ghostty
    imv
    sshfs
    alacritty
    fuzzel
    shotcut
    audacity
    vlc
    readest
    kdePackages.kate
    mpv
    joshuto
    chromium
    libreoffice
    ripgrep-all
    rnote
    opentabletdriver
    xournalpp
    pdftk
    pcmanfm
    zathura
    kdePackages.okular
  ];

  xdg.enable = true;

  xdg.userDirs = {
    enable = true;
    documents = "${config.home.homeDirectory}/doc";
    download = "${config.home.homeDirectory}/down";
    pictures = "${config.home.homeDirectory}/pic";
    setSessionVariables = true;
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "image/png" = [ "imv.desktop" ];
      "image/jpeg" = [ "imv.desktop" ];
      "image/gif" = [ "imv.desktop" ];
      "image/bmp" = [ "imv.desktop" ];
    };
  };
}
