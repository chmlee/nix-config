# hosts/common/services/librechat.nix
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.my.services.librechat;
in
{
  options.my.services.librechat = {
    enable = lib.mkEnableOption "LibreChat (self-hosted, direct service)";
  };

  config = lib.mkIf cfg.enable {
    # --- secrets (sops, running directly in the VM) ---
    sops.secrets.librechat_mistral_api_key = { };
    # sops.secrets.librechat_anthropic_api_key = { };
    sops.secrets.librechat_openrouter_api_key = { };
    sops.secrets.librechat_jwt_secret = { };
    sops.secrets.librechat_jwt_refresh_secret = { };
    sops.secrets.librechat_creds_key = { };
    sops.secrets.librechat_creds_iv = { };

    # templated env file — same pattern, no bindMount needed anymore
    sops.templates."librechat.env" = {
      owner = "root";
      group = "root";
      mode = "0600";
      content = ''
        MISTRAL_API_KEY=${config.sops.placeholder.librechat_mistral_api_key}
        OPENROUTER_API_KEY=${config.sops.placeholder.librechat_openrouter_api_key}
        JWT_SECRET=${config.sops.placeholder.librechat_jwt_secret}
        JWT_REFRESH_SECRET=${config.sops.placeholder.librechat_jwt_refresh_secret}
        CREDS_KEY=${config.sops.placeholder.librechat_creds_key}
        CREDS_IV=${config.sops.placeholder.librechat_creds_iv}
        ALLOW_REGISTRATION=true
      '';
    };

    nixpkgs.config.allowUnfreePredicate =
      pkg:
      builtins.elem (lib.getName pkg) [
        "mongodb"
        "mongodb-ce"
      ];

    services.librechat = {
      enable = true;
      enableLocalDB = true;
      credentialsFile = config.sops.templates."librechat.env".path; # read directly, no container bind
      env.HOST = "0.0.0.0";
      settings = {
        version = "1.2.1";

        endpoints.custom = [
          {
            name = "Mistral";
            apiKey = "\${MISTRAL_API_KEY}";
            baseURL = "https://api.mistral.ai/v1";
            models = {
              default = [
                "mistral-large-latest"
                "mistral-small-latest"
                "codestral-latest"
              ];
              fetch = true;
            };
            titleConvo = true;
            titleModel = "mistral-small-latest";
            modelDisplayLabel = "Mistral";
            dropParams = [
              "stop"
              "user"
              "frequency_penalty"
              "presence_penalty"
            ];
          }
          {
            name = "OpenRouter";
            apiKey = "\${OPENROUTER_API_KEY}";
            baseURL = "https://openrouter.ai/api/v1";
            models = {
              default = [
                "anthropic/claude-sonnet-4.5"
                "openai/gpt-5"
                "google/gemini-2.5-pro"
                "x-ai/grok-4"
              ];
              fetch = true; # OpenRouter exposes /api/v1/models
            };
            titleConvo = true;
            titleModel = "openai/gpt-4o-mini"; # cheap titler via OpenRouter
            modelDisplayLabel = "OpenRouter";
            dropParams = [
              "user"
              "frequency_penalty"
              "presence_penalty"
            ];
          }
        ];
      };
    };

    services.mongodb = {
      enable = true;
      package = pkgs.mongodb-ce;
      bind_ip = "127.0.0.1";
    };

    networking.firewall.allowedTCPPorts = [ 3080 ];
    # system.stateVersion = lib.mkDefault "26.06";
  };
}
