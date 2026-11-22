#{ config, lib, pkgs, inputs, ... }:
{
    programs.virt-manager.enable = true;
    
    virtualisation = {
	libvirtd.enable = true;
	docker = {
	    enable = false;

	    storageDriver = "btrfs";
	    rootless = {
		enable = true;
		setSocketVariable = true;
		daemon.settings = {
		    data-root = "~/.local/docker";
		    dns = [ "1.1.1.1" "8.8.8.8" ];
		    registry-mirrors = [ "https://mirror.gcr.io" ];
		};
	    };
	};
    };
}
