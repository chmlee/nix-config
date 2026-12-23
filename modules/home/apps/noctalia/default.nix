{
  config,
  lib,
  inputs,
  ...
}:

let
  cfg = config.my.home.apps.noctalia;
  settings = builtins.fromTOML (builtins.readFile ./config.toml);
in
{
  # Importing the module only declares programs.noctalia.* options. Noctalia
  # remains inactive unless my.home.apps.noctalia.enable is true.
  imports = [ inputs.noctalia.homeModules.default ];

  options.my.home.apps.noctalia = {
    enable = lib.mkEnableOption "Noctalia desktop shell";
  };

  config = lib.mkIf cfg.enable {
    programs.noctalia = {
      enable = true;
      systemd.enable = true;
      inherit settings;
    };
  };
}
