{ ... }:
{
  imports = [
    ./clanker
    ./root
  ];

  my.users = {
    clanker.enable = true;
    root.enable = true;
  };
}
