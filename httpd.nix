#{ config, pkgs, ... }:

{
 services.httpd = {
	enable = true;
	virtualHosts = {
	    "mwin.example.org" = {
		documentRoot = "/webroot/mwin.example.org";
		adminAddr = "mwindaacelengwe@gmail.com";
		forceSSL = true;
		enableACME = true;
	    };
	};
    };
 security.acme.acceptTerms = true;
}
