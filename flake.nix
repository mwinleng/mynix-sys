{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    hyprland.url = "github:hyprwm/Hyprland";
    noctalia = {
      url = "github:noctalia-dev/noctalia";
    };
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
#    qylock.url = "github:Darkkal44/qylock";
  };

  outputs = { hyprland, self, nixpkgs, ... }@inputs: 
  {
  nixosConfigurations.THINKCHAD = nixpkgs.lib.nixosSystem {
   system = "x86_64-linux";
   specialArgs = { inherit inputs; };
   modules = [
     ./configuration.nix
   #  qylock.nixosModules.default
   #  ({ pkgs, ... }: {
   #    services.displayManager.sddm.enable = true;
   #    services.displayManager.sddm.wayland.enable = true;

   #    programs.qylock = {
   #      enable = true;
   #      theme = "pixel-coffee";
   #      sddm.enable = true;
   #      quickshell.enable = true;
   #    };
   #  })
    ]; 
   };
  };
}
