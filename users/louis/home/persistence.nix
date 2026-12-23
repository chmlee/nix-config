{ ... }:
{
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
}
