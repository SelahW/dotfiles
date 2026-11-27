# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{pkgs, ...}: {
  imports = [
  ./hardware-configuration.nix
  ];

  # Settings
  nix.settings = {
      experimental-features = [ "nix-command" "flakes" ];
      warn-dirty = false;
      auto-optimise-store = true;
  };
  nixpkgs.config.allowUnfree = true;
  
  # Graphics & OTD
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };
    opentabletdriver.enable = true;
    uinput.enable = true;
  };

  services = {
    # Audio  
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;
    };
    # XMonad, Ly, xscreensaver
    xserver = {
      enable = true;
      windowManager.xmonad.enable = true;
    };
    displayManager.ly.enable = true;
    xscreensaver.enable = true;
    libinput = {
      enable = true;
      mouse.middleEmulation = false;
      touchpad.middleEmulation = false;
    };
    # Keyboard layout
    xserver.xkb = {
      layout = "us";
      variant = "";
    };
  };

  # XDG Portal
  xdg.portal = {
    enable = true;
    config.common = {
      default = [ "gtk" ];
      "org.freedesktop.impl.portal.ScreenCast" = [ "xapp" "gtk" ];
      "org.freedesktop.impl.portal.Screenshot" = [ "xapp" "gtk" ];
    };
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-xapp
    ];
  };

  security.pam.services.xscreensaver.enable = true;
  security.rtkit.enable = true;

  # Bootloader.
  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
      consoleMode = "max";
    };
    efi.canTouchEfiVariables = true;
  };
  boot = {
    kernelModules = [ "uinput" ];
    binfmt.emulatedSystems = [ "aarch64-linux" ];
  };

  # Networking
  networking.hostName = "theo-desktop";
  networking.networkmanager.enable = true;

  # Locale and time zone.
  time.timeZone = "America/Chicago";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

 # User account
  users.users = {
    "theo" = {
      isNormalUser = true;
      description = "Theo Koss";
      extraGroups = ["networkmanager" "wheel" "input" "uinput"];
      packages = [];
    };
  };

  # System Packages
  environment.systemPackages = with pkgs; [xinit xscreensaver];
  
  # Dbus and Zsh
  programs = {
    dconf.enable = true;
    zsh.enable = true;
  };
  # For Ladybird
  fonts.fontDir.enable = true;

  # ZSH default
  users.defaultUserShell = pkgs.zsh;

  # See man configuration.nix or https://nixos.org/nixos/options.html
  system.stateVersion = "26.05";
}
