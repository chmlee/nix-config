{
  config,
  pkgs,
  inputs,
  ...
}:
{
  home.username = "louis";
  home.homeDirectory = "/home/louis";
  home.stateVersion = "25.11";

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
    starship.enable = true;
    zsh.enable = true;
    firefox.enable = true;
    neovim.enable = true;
    ssh = {
      enable = true;
      liacsUsername = "s4888065";
    };
    # ssh.enable = true;
    git.enable = true;
    sway.enable = true;
    zotero.enable = true;
    thunderbird.enable = true;
    kitty.enable = true;
    zellij.enable = true;
    vscode.enable = true;
    pi-coding-agent.enable = true;
    noctalia.enable = true;
    tmux.enable = true;
  };

  my.home.dev = {
    r.enable = true;
    python.enable = true;
  };

  my.home.sops.enable = true;

  home.sessionVariables = {
    # QUARTO_R = "/etc/profiles/per-user/louis/bin/R";
  };

  home.packages =
    let
      unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    with pkgs;
    [
      (pkgs.buildFHSEnv {
        name = "spss";
        targetPkgs = pkgs: with pkgs; [ wineWow64Packages.full ];
        runScript = pkgs.writeShellScript "spss" ''
          export WINEPREFIX="$HOME/.wine-spss"
          export WINEDEBUG="-all"
          FONTDIR="$WINEPREFIX/drive_c/windows/Fonts"

          if [ ! -f "$WINEPREFIX/.fonts-ok" ]; then
            mkdir -p "$FONTDIR"
            # copy real fonts from their exact nix store paths - no sandbox guessing
            for pkg in ${pkgs.liberation_ttf} ${pkgs.dejavu_fonts}; do
              find "$pkg" -type f -iname '*.ttf' -exec cp -u {} "$FONTDIR/" \;
            done

            # register them via a .reg import (same mechanism winetricks uses)
            REG="$WINEPREFIX/fonts.reg"
            {
              printf 'REGEDIT4\r\n\r\n[HKEY_LOCAL_MACHINE\Software\Microsoft\Windows NT\CurrentVersion\Fonts]\r\n'
              while IFS= read -r f; do
                base="$(basename "$f")"
                name="''${base%.*}"
                printf '"%s (TrueType)"="%s"\r\n' "$name" "$base"
              done < <(find "$FONTDIR" -maxdepth 1 -iname '*.ttf')
            } > "$REG"
            wine regedit /s "$REG"

            touch "$WINEPREFIX/.fonts-ok"
          fi
          # HiDPI: 96 * niri's actual output scale
          wine reg add 'HKCU\Control Panel\Desktop' /v LogPixels /t REG_DWORD /d 192 /f

          exec wine "$WINEPREFIX/drive_c/Program Files/IBM/SPSS Statistics/stats.exe"
        '';
      })
      wineWow64Packages.stable
      hyfetch
      ranger
      anki
      duckdb
      poppler-utils
      ghostty
      imv
      sshfs
      # unstable.pi-coding-agent
      alacritty
      file
      jq
      smassh
      vial
      fuzzel
      # kdePackages.kdenlive
      shotcut
      entr
      inetutils
      lazygit
      audacity
      gzip
      poetry
      cmdstan
      stanc
      asciinema
      asciinema-agg
      vlc
      readest
      kdePackages.kate
      yt-dlp
      mpv
      youtube-tui
      joshuto
      unzip
      chromium
      pandoc
      libreoffice
      btop
      ripgrep-all
      rnote
      opentabletdriver
      xournalpp
      pdftk
      pcmanfm
      zathura
      sqlitebrowser
      kdePackages.okular
    ];

  xdg.enable = true;

  xdg.userDirs = {
    enable = true;
    documents = "${config.home.homeDirectory}/doc";
    download = "${config.home.homeDirectory}/down";
    pictures = "${config.home.homeDirectory}/pic";
    setSessionVariables = true;
    # extraConfig = "${config.home.homeDirectory}/.config";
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

  home.persistence."/persist" = {
    directories = [
      "dev"
      "doc"
      "down"
      "pic"
      "test"
      "vm"
      "note"
      "music"
      "vid"
      ".ssh"

      ".local/share/jupyter/runtime" # needed for molten

      ".config/xournalpp"

      # steam related stuff
      ".steam"
      ".local/share/Steam"
    ];
    files = [
    ];
  };

  programs.zsh = {
    enable = true;
  };

  home.sessionVariables = {
    SOPS_AGE_KEY_FILE = "/persist/sops/key.txt";
  };

  services.ssh-agent.enable = true;

}
