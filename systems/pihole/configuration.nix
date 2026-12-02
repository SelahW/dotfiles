{pkgs, ...}: {
  imports = [
    ./hardware-configuration.nix
  ];
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
      trusted-users = [ "root" "theo" ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };
  boot = {
    loader.grub.enable = false;
    loader.generic-extlinux-compatible.enable = true;
    kernelPackages = pkgs.linuxPackages;
  }; 

  networking = {
    hostName = "TheoPi";
    useDHCP = false;
    interfaces.enu1u1.useDHCP = false;
    interfaces.enu1u1.ipv4.addresses = [{
        address = "192.168.1.57";
        prefixLength = 24;
    }];
    defaultGateway = "192.168.1.1";
    nameservers = [ "1.1.1.1" ];
    firewall = {
      enable = true;
      trustedInterfaces = [ "tailscale0" ];
      allowedTCPPorts = [ 22 53 80 8080 ];
      allowedUDPPorts = [ 53 41641 ];
    };
  };
  services = {
    openssh = {
      enable = true;
      settings.PermitRootLogin = "no";
    };
    pihole-ftl = {
      enable = true;
      settings = {
        dns = {
          upstreams = [ "9.9.9.9" "1.0.0.1" ];
          domainNeeded = true;
          bogusPriv = true;
          dnssec = true;
          listeningMode = "all";
          hosts = [
            "192.168.1.57 rss.home"
            "192.168.1.57 pihole.home"
          ];
        };
        privacy.level = 0;
        webserver.api.pwhash = "51eaa15720561afb4816e421d6528fb581d603f509d3e2d4188b53654dacd472";
      };
      lists = [{
        url = "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts";
        type = "block";
        enabled = true;
      }];
    };
    pihole-web = {
      enable = true;
      ports = [ "8081" ];
    };
    tailscale = {
      enable = true;
      useRoutingFeatures = "server";
    };
    miniflux = {
      enable = true;
      config = {
        LISTEN_ADDR = "0.0.0.0:8080";
        BASE_URL = "http://100.123.27.0:8080";
        CREATE_ADMIN = 1;
      };
      adminCredentialsFile = "/etc/miniflux-admin";
    };
    caddy = {
      enable = true;
      virtualHosts = {
        "http://rss.home".extraConfig = ''
          reverse_proxy 127.0.0.1:8080  
        '';
        "http://pihole.home".extraConfig = ''
            reverse_proxy 127.0.0.1:8081
        '';
      };
    };
    journald.extraConfig = "SystemMaxUse=100M";
  };
  environment.systemPackages = with pkgs; [ vim git curl ];
  users.users.theo = {
    isNormalUser = true;
    extraGroups = [ "networkmanager" "wheel" ];
  };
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
  console.keyMap = "us";
  zramSwap.enable = true;
  swapDevices = [ { device ="/swapfile"; size = 2048; } ];
  system.stateVersion = "26.05";
}
