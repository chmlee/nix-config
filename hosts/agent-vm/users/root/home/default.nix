{ ... }:
{
  imports = [ ./apps ];

  home.username = "root";

  home.enableNixpkgsReleaseCheck = false;

  home.stateVersion = "26.11";
}
