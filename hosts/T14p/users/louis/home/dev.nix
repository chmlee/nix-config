{ pkgs, ... }:
{
  my.home.dev = {
    r.enable = true;
    python.enable = true;
  };

  home.packages = with pkgs; [
    duckdb
    poetry
    cmdstan
    stanc
    pandoc
    sqlitebrowser
  ];
}
