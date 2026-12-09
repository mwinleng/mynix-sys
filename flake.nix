{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    hyprland.url = "github:hyprwm/Hyprland";
    llm-agents.url = "github:numtide/llm-agents.nix";
    noctalia = {
      url = "github:noctalia-dev/noctalia";
    };
    qylock.url = "github:Darkkal44/qylock";
    pleamar-wm = {
	    url = "github:k4ditano/pleamar-wm";
	};
  };

  outputs = { hyprland, self, nixpkgs, qylock, ... }@inputs: 
  {
  nixosConfigurations.THINKCHAD = nixpkgs.lib.nixosSystem {
   system = "x86_64-linux";
   specialArgs = { inherit inputs; };
   modules = [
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
