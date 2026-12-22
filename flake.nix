{
  description = "My NixOS flake";

  inputs = {
    # nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    disko = {
      # url = "github:nix-community/disko/latest";
      url = "github:nix-community/disko/v1.12.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence = {
      url = "github:nix-community/impermanence";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-anywhere = {
      url = "github:nix-community/nixos-anywhere";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    quarto-nixpkgs.url = "github:NixOS/nixpkgs/a4e5ead1d851c82974977697aa298a37381c2bbb";

    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixos-anywhere,
      ...
    }@inputs:
    let
      system = "x86_64-linux";

      mkHost =
        {
          host,
          specialArgs ? { },
          modules ? [ ],
        }:
        nixpkgs.lib.nixosSystem {
          inherit system;

          specialArgs = {
            inherit inputs self;
          }
          // specialArgs;

          modules = [
            ./hosts/${host}/configuration.nix

            ./users/default.nix
            self.nixosModules.default

            inputs.disko.nixosModules.disko
            inputs.impermanence.nixosModules.impermanence
            inputs.home-manager.nixosModules.home-manager
            inputs.sops-nix.nixosModules.sops

            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = {
                inherit inputs self;
              }
              // specialArgs;
            }
          ]
          ++ modules;
        };

      mkMicrovm =
        host:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs self; };
          modules = [
            self.nixosModules.default
            inputs.disko.nixosModules.disko
            inputs.impermanence.nixosModules.impermanence
            inputs.home-manager.nixosModules.home-manager
            inputs.sops-nix.nixosModules.sops
            inputs.microvm.nixosModules.microvm
            # inputs.noctalia.homeModules.default
            ./hosts/${host}/configuration.nix
          ];
        };
    in
    {
      packages.${system} =
        let
          pkgs = nixpkgs.legacyPackages.${system};
          vmRun = name: script: pkgs.writeShellScriptBin name script;
        in
        {
          nixos-anywhere = nixos-anywhere.packages.${system}.nixos-anywhere;

          solaria-rebuild = vmRun "solaria-rebuild" ''
            ${pkgs.nix}/bin/nix build -o ~/vm/solaria/runner \
              /etc/nixos#nixosConfigurations.solaria.config.microvm.declaredRunner
          '';

          solaria-boot = vmRun "solaria-boot" ''
            exec ~/vm/solaria/runner/bin/microvm
          '';
        };

      nixosModules.default = import ./modules/nixos;

      homeManagerModules.default = import ./modules/home;

      nixosConfigurations = {
        T14p = mkHost { host = "T14p"; };
        solaria = mkMicrovm "solaria";
      };
    };
}
