{ nixpkgs, inputs }:
{
  system,
  specialArgs ? { },
  modules ? [ ],
}:
nixpkgs.lib.nixosSystem {
  inherit system specialArgs;

  modules = [
    inputs.microvm.nixosModules.microvm
  ] ++ modules;
}
