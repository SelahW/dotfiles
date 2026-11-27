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
      allowedTCPPorts = [ 22 53 80 8888 ];
      allowedUDPPorts = [ 53 ];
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
      ports = [ "80" ];
    };
    searx = {
      enable = true;
      redisCreateLocally = false;
      environmentFile = "/etc/searxng.env";
      settings = {
        use_default_settings = true;
        server = {
          bind_address = "0.0.0.0";
          port = 8888;
          secret_key = "@SEARXNG_SECRET@";
          limiter = false;
          public_instance = false;
          image_proxy = true;
          method = "GET";
        };
        general = {
          instance_name = "Theo-Search";
          privacypolicy_url = false;
          donation_url = false;
          contact_url = false;
          enable_metrics = false;
        };
        ui = {
          default_theme = "simple";
          theme_args.simple_style = "dark";
          default_locale = "en";
          query_in_title = true;
          infinite_scroll = false;
          center_alignment = true;
        };
        search = {
          autocomplete = "google";
          formats = [ "html" "json" ];
          default_lang = "en-US";
          ban_time_on_fail = 5;
          max_ban_time_on_fail = 120;
          suspended_times = {
            SearxEngineAccessDenied = 300;
            SearxEngineCaptcha = 300;
            SearxEngineTooManyRequests = 120;
          };
        };
        outgoing = {
          request_timeout = 1.8;
          max_request_timeout = 3.5;
          pool_connections = 25;
          pool_maxsize = 15;
          enable_http2 = true;
        };
        engines = [
          { name = "brave"; disabled = true; }
          { name = "duckduckgo"; disabled = true; }
          { name = "startpage"; disabled = true; }
          { name = "qwant"; disabled = true; }
          { name = "bing"; disabled = false; weight = 2; }
          { name = "google"; disabled = false; weight = 1; }
          { name = "wikipedia"; disabled = false; }
        ];
      };
    };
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
  swapDevices = [ { device ="/swapfile"; size = 2048; } ];
  system.stateVersion = "26.05";
}
