{ pkgs, ... }:
{
  home.packages = [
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
    pkgs.wineWow64Packages.stable
  ];
}
