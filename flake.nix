{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    hyprland.url = "github:hyprwm/Hyprland";
    nixos-hardware = {
      url = "github:Nixos/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { hyprland, self, nixpkgs, nixos-hardware }@inputs: 
  {
  nixosConfigurations.tuxburd = nixpkgs.lib.nixosSystem {
   specialArgs = { inherit inputs; };
   modules = [
     ./configuration.nix
     nixos-hardware.nixosModules.lenovo-thinkpad-t480
    ]; 
   };
  };
}
