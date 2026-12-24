{ pkgs, ... }:
{
  home.packages = with pkgs; [
    anki
    yt-dlp
    youtube-tui
    asciinema
    asciinema-agg
  ];
}
