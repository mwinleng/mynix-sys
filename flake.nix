{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    hyprland.url = "github:hyprwm/Hyprland";
  };

  outputs = { hyprland, self, nixpkgs, }@inputs: 
  {
  nixosConfigurations.tuxburd = nixpkgs.lib.nixosSystem {
   specialArgs = { inherit inputs; };
   modules = [
     ./configuration.nix
    ]; 
   };
  };
}
