#{ config, pkgs, ... }:

{
 services.httpd = {
	enable = true;
	logFormat = "common";
    };
}
