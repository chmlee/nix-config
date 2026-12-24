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
}
