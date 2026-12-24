{
  config,
  lib,
  ...
}:
let
  cfg = config.my.home.infra.persistence;
in
{
  config = lib.mkMerge [
    {
      my.home.infra.persistence = {
        enable = true;
        path = "/persist";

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
      };
    }

    (lib.mkIf cfg.enable {
      home.persistence.${cfg.path} = {
        directories = cfg.directories;
        files = cfg.files;
      };
    })
  ];
}
