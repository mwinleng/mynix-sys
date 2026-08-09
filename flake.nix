{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    hyprland.url = "github:hyprwm/Hyprland";
    noctalia = {
      url = "github:noctalia-dev/noctalia";
    };
  };

  outputs = { hyprland, self, nixpkgs, ... }@inputs: 
  {
  nixosConfigurations.THINKCHAD= nixpkgs.lib.nixosSystem {
   specialArgs = { inherit inputs; };
   modules = [
     ./configuration.nix
    ]; 
   };
  };
}
