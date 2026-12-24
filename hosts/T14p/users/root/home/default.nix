{ ... }:
{
  imports = [ ./apps ];

  home.username = "root";

  home.enableNixpkgsReleaseCheck = false;

  home.stateVersion = "25.11";
}
