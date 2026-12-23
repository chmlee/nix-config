{ pkgs, ... }:
{
  my.home.apps = {
    zotero.enable = true;
    thunderbird.enable = true;
  };

  home.packages = with pkgs; [
    anki
    yt-dlp
    youtube-tui
    asciinema
    asciinema-agg
  ];
}
