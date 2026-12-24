{ ... }:
{
  imports = [
    ./louis
    ./root
  ];

  my.users = {
    louis = {
      enable = true;
    };
    root = {
      enable = true;
    };
  };
}
