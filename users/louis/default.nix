{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.users.louis;
in
{
  options.my.users.louis = {
    enable = lib.mkEnableOption "the louis user account";
    hm.enable = lib.mkEnableOption "Home Manager configuration for louis";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      sops.secrets."users/louis/hashedPassword" = {
        neededForUsers = true;
      };

      # OpenRouter key for pi. Decrypted by the system sops service at boot;
      # owned by louis so the wrapper in modules/home/apps/pi.nix can read it.
      sops.secrets.pi_openrouter_api_key.owner = "louis";
      sops.secrets.pi_mistral_api_key.owner = "louis";

      users.users.louis = {
        isNormalUser = true;
        description = "Louis Chih-Ming Lee";
        extraGroups = [
          "wheel"
          "networkmanager"
          "video"
          "nixos-config"
        ];
        hashedPasswordFile = config.sops.secrets."users/louis/hashedPassword".path;
        shell = pkgs.zsh;
      };

      programs.zsh.enable = true;
    })

    (lib.mkIf (cfg.enable && cfg.hm.enable) {
      home-manager.users.louis = {
        imports = [
          ./home-manager
        ];
      };
    })
  ];
}
