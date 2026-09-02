# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, inputs, ... }:
let
  bsolTheme = pkgs.fetchFromGitHub {
    owner = "harishnkr";
    repo = "bsol";
    rev = "master";
    sha256 = "1nhazccsp71lxjyw15lns2gpch182j66d54qw8spzlniv5yk4gvj";
  };
in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  nix.settings.experimental-features = "nix-command flakes";
  nixpkgs.config.allowUnfree = true;

  #Luks encryption
   boot.initrd.luks.devices."cryptroot" = {
   device = "/dev/disk/by-uuid/8b642762-d825-43db-8380-414c9391abba";
   preLVM = true;
   };

  #bootloader
   boot.loader.grub = {
   enable = true;
   efiSupport = true;
   device = "nodev";
   configurationLimit = 6;
   useOSProber = true;
   enableCryptodisk = true;
   theme = "${bsolTheme}/bsol";
   extraEntries = "\nmenuentry \"Uefi Firmware Settings\" {\n fwsetup \n}\n";
   gfxmodeEfi = "1920x1080,auto";
   };
   
  boot.loader.efi = {
  canTouchEfiVariables = true;
  efiSysMountPoint = "/boot";
  };

  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  services.flatpak.enable = true;
  services.displayManager.generic.environment = {
    XCURSOR_THEME = "Bibata-Modern-Ice";
    XCURSOR_SIZE = "24";
  };
    # Note that the code from here to the next comment was written by claude
    systemd.user.services.niri-env-import = {
	description = "Import niri session environment into systemd/D-Bus";
	script = ''
	    ${pkgs.dbus}/bin/dbus-update-activation-environment --systemd \
      WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP NIXOS_OZONE_WL
	    ${pkgs.systemd}/bin/systemctl --user import-environment \
      WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP
	'';
	wantedBy = [ "niri.service" ];
	before = [ "quickshell.service" "mako.service" "swaybg.service" ];
    };

    systemd.user.services.mako = {
	description = "Mako notification daemon";
	after = [ "graphical-session.target" "niri-env-import.service" ];
	partOf = [ "graphical-session.target" ];
	wantedBy = [ "niri.service" ];
	serviceConfig = {
	    ExecStart = "${pkgs.mako}/bin/mako";
	    Restart = "on-failure";
	    RestartSec = 2;
	};
    };

    systemd.user.services.swaybg = {
	description = "Wallpaper (swaybg)";
	after = [ "graphical-session.target" "niri-env-import.service" ];
	partOf = [ "graphical-session.target" ];
	wantedBy = [ "niri.service" ];
	serviceConfig = {
	    ExecStart = "${pkgs.swaybg}/bin/swaybg -i /home/tuxi/Downloads/943275.jpg -m fill";
	    Restart = "no";
	};
    };
    ##################End

   environment.variables.EDITOR = pkgs.lib.mkOverride 0 "helix";
   networking.hostName = "THINKCHAD"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager = {
    enable = true;
    insertNameservers = ["1.1.1.1""1.0.0.1"];
  };
  networking.nameservers = [ "1.1.1.1" "1.0.0.1" ];

  # Set your time zone.
   time.timeZone = "Africa/Lusaka";

   i18n.defaultLocale = "en_US.UTF-8";
   console = {
     font = "Lat2-Terminus16";
     useXkbConfig = true; # use xkb.options in tty.
   };
  programs.steam = {
    enable = true;
    dedicatedServer.openFirewall = true;
    remotePlay.openFirewall = true;
  };

  fonts.packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-code
    ]; 
  # Enable the X11 windowing system.
   services.xserver.enable = true;
   programs.hyprland = {
     enable =  true;
     package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
     portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
   };
   services.upower = {
     enable = true;
     ignoreLid = false;
   };

   services.thermald = {
     enable = true;
   };
   
   hardware.bluetooth.enable = true;
   programs.xwayland.enable = true;
   programs.nix-ld.enable = true;

   #theming
   services.displayManager.sddm = {
     enable = true;
     wayland = {
       enable = false;
       compositor = "kwin";
     };
     package = pkgs.kdePackages.sddm;
     settings = {
       Theme = {
         CursorTheme = "Bibata-Modern-Ice";
         CursorSize = 24;
       };
       General = {
         GreeterEnvironment = "XCURSOR_THEME=Bibata-Modern-Ice,XCURSOR_SIZE=24,XKB_DEFAULT_LAYOUT=us";
       };
     };
   };
   programs.niri.enable = true;
   #services
   services.udisks2.enable = true; 

    services.dbus.enable = true;
#    services.tlp = {
 #    enable = true;
  #   pd.enable = true;
   # };
    
    services.power-profiles-daemon.enable = true;
  
  # Configure keymap in X11
   services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
   services.pipewire = {
     enable = true;
     pulse.enable = true;
   };
   programs.localsend = {
     package = pkgs.localsend;
     enable = true;
     openFirewall = true;
   };
  # Enable touchpad support (enabled default in most desktopManager).
   services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
   users.users.tuxi = {
     isNormalUser = true;
     extraGroups = ["libvirtd" "wheel" ]; # Enable ‘sudo’ for the user.
     packages = with pkgs; [
       tree
     ];
   };
  users.defaultUserShell = pkgs.fish;
  programs.fish = {
    enable = true;

  };
  programs.neovim = {
    enable = true;
    viAlias = true;
  };
  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
   environment.systemPackages = with pkgs; [
     nixd
     tree-sitter
     screen
     jetbrains-mono
     bibata-cursors
     nixfmt
     bash-language-server
     lua-language-server
     inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
     swaybg
     mangohud
     protonup-ng
     kdePackages.breeze-grub
     networkmanager_dmenu
     nodejs
     dbus
     cmatrix
     inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
     adwaita-icon-theme
     noto-fonts-color-emoji
     fish
     kitty
     pass
     sqls
     discord
     sqlfluff
     fd
     ripgrep
     fzf
     gnumake
     gcc
     unzip
     pyright
     python3
     qemu
     fetch
     black
     clang-tools
     vscode-langservers-extracted
     kdePackages.qtdeclarative
     asm-lsp
     wget
     git 
     fastfetch
     tlp
     niri
     tlp-pd
     qt6.qtdeclarative
     dbus
     hyprland
     hyprcursor
     quickshell
     wezterm
     zellij
     rofi
     qt5.qtsvg
     qt5.qtimageformats
     qt5.qtmultimedia
     qt5.qtdeclarative
     qt6.qt5compat
     flatpak
     curl
     btop
     cava
     cowsay
     mako
     bluez
     jq
     noto-fonts
     qt6.qtwayland
     libsForQt5.qtwayland
     cliphist
     gimp
     nautilus
     swayidle
     keyd
     dnsmasq
     gnome-keyring
     bat
     polkit_gnome
  ];

xdg.portal = {
  enable = true;
  extraPortals = with pkgs; [
    xdg-desktop-portal-gtk
    xdg-desktop-portal-gnome
  ];
};

services.keyd = {
  enable = true;
  keyboards = {
    default = {
      ids = [ "*" ]; 
      settings = {
        main = {
          # Maps Caps Lock to escape when tapped, and switches to the 'vim_arrows' layer when held
          capslock = "overload(vim_arrows, esc)";
        };
        "vim_arrows:C" = {
          # Core Movement Row (h j k l)
          h = "left";
          j = "down";
          k = "up";
          l = "right";
          
          # Home and End (Mapped to i and a)
          i = "home";
          a = "end";
            
          #delete and backspace
          p = "backspace";
          o = "delete";
          
          # Page Up and Page Down (Mapped to u and d)
          u = "pageup";
          d = "pagedown";
        };
      };
    };
  };
};


  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
   programs.mtr.enable = true;
   programs.gnupg.agent = {
     enable = true;
     enableSSHSupport = true;
   };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
   services.openssh.enable = true;

  networking.firewall.trustedInterfaces = ["virbr0"];

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}

