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

    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    quarto-nixpkgs.url = "github:NixOS/nixpkgs/a4e5ead1d851c82974977697aa298a37381c2bbb";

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
      commonSpecialArgs = {
        inherit inputs self;
      };

      homeManagerModule =
        { inputs, self, ... }:
        {
          imports = [
            inputs.home-manager.nixosModules.home-manager
          ];

          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = {
            inherit inputs self;
          };
          home-manager.sharedModules = [
            inputs.sops-nix.homeManagerModules.sops
            self.homeManagerModules.default
          ];
        };

      makeVm = import ./lib/make-vm.nix {
        inherit nixpkgs inputs;
      };
    in
    {
      packages.${system} = {
        nixos-anywhere = nixos-anywhere.packages.${system}.nixos-anywhere;
        run-agent-vm = self.nixosConfigurations.agent-vm.config.microvm.declaredRunner;
      };

      nixosModules.default = import ./modules/nixos;

      homeManagerModules.default = import ./modules/home;

      nixosConfigurations = {
        T14p = nixpkgs.lib.nixosSystem {
          inherit system;

          specialArgs = commonSpecialArgs;

          modules = [
            ./hosts/T14p/nixos
            self.nixosModules.default

            homeManagerModule
            inputs.sops-nix.nixosModules.sops
            inputs.disko.nixosModules.disko
            inputs.impermanence.nixosModules.impermanence
          ];
        };

        agent-vm = makeVm {
          inherit system;
          specialArgs = commonSpecialArgs;

          modules = [
            ./hosts/agent-vm/nixos
            ./modules/nixos/infra/microvm/storage.nix
            ./modules/nixos/os/policy.nix
            homeManagerModule
            inputs.impermanence.nixosModules.impermanence
          ];
        };
      };
    };
}
