{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  cfg = config.my.home.apps.pi-coding-agent;
  unstable = import inputs.nixpkgs-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    config = pkgs.config;
  };
in
{
  options.my.home.apps.pi-coding-agent = {
    enable = lib.mkEnableOption "pi coding agent";
  };

  config = lib.mkIf cfg.enable {
    # Wrapper, not the bare package. openrouter is a built-in pi provider that
    # reads OPENROUTER_API_KEY, so pin that variable to pi's own key for this
    # process only -- other OpenRouter apps keep theirs. Shell-agnostic, since
    # it works however pi is launched (exec keeps flags, stdin, exit codes).
    #
    # Secret is declared NixOS-side in hosts/T14p/users/louis/default.nix (owner = louis),
    # which is the mechanism already proven here by the leiden wifi config:
    # the system sops service writes it to /run/secrets at boot.
    home.packages = [
      (pkgs.writeShellScriptBin "pi" ''
        openrouter_secret=/run/secrets/pi_openrouter_api_key
        if [ -r "$openrouter_secret" ]; then
          OPENROUTER_API_KEY="$(cat "$openrouter_secret")"
          export OPENROUTER_API_KEY
        else
          echo "pi: cannot read $openrouter_secret" >&2
        fi

        mistral_secret=/run/secrets/pi_mistral_api_key
        if [ -r "$mistral_secret" ]; then
          MISTRAL_API_KEY="$(cat "$mistral_secret")"
          export MISTRAL_API_KEY
        else
          echo "pi: cannot read $mistral_secret" >&2
        fi

        exec ${unstable.pi-coding-agent}/bin/pi "$@"
      '')
    ];

    # Root fs is impermanent on T14p; without this, pi state dies on reboot.
    home.persistence."/persist".directories = [ ".pi" ];
  };
}
