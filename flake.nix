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
    in
    {
      packages.${system} = {
        nixos-anywhere = nixos-anywhere.packages.${system}.nixos-anywhere;
      };

      nixosModules = {
        default = import ./modules/nixos;

        home-manager = import ./profiles/home-manager.nix;
        sops = import ./profiles/sops.nix;
        disko = import ./profiles/disko.nix;
        impermanence = import ./profiles/impermanence.nix;
        integrations = import ./profiles;
      };

      homeManagerModules.default = import ./modules/home;

      nixosConfigurations = {
        T14p = nixpkgs.lib.nixosSystem {
          inherit system;

          specialArgs = commonSpecialArgs;

          modules = [
            ./hosts/T14p/configuration.nix

            ./users/louis/nixos.nix
            ./users/root/nixos.nix
            ./users/louis/home-manager.nix
            ./users/root/home-manager.nix
            self.nixosModules.default

            self.nixosModules.home-manager
            self.nixosModules.sops
            self.nixosModules.disko
            self.nixosModules.impermanence
          ];
        };
      };
    };
}
