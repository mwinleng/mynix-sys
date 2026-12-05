{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    hyprland.url = "github:hyprwm/Hyprland";
    noctalia = {
      url = "github:noctalia-dev/noctalia";
    };
    qylock.url = "github:Darkkal44/qylock";
    pleamar-wm.url = {
	    url = "github:k4ditano/pleamar-wm";
	    inputs.nixpkgs.follows = "nixpkgs";
	};
  };

  outputs = { hyprland, self, nixpkgs, qylock,pleamar-wm, ... }@inputs: 
  {
  nixosConfigurations.THINKCHAD = nixpkgs.lib.nixosSystem {
   system = "x86_64-linux";
   specialArgs = { inherit inputs; };
   modules = [
     pleamar-wm.nixosModules.default
     ./configuration.nix
     qylock.nixosModules.default
     ({ pkgs, ... }: {

       programs.qylock = {
         enable = true;
         theme = "pixel-coffee";
         sddm.enable = true;
         quickshell.enable = true;
       };
     })
    ]; 
   };
  };
}
