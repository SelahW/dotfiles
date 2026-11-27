{
  description = "My System Flake";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:nixos/nixos-hardware/master";
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs = { nixpkgs.follows = "nixpkgs"; };
    };
  };

  outputs = { nixpkgs, nixos-hardware, home-manager, spicetify-nix, ... }@inputs:
    {
      nixosConfigurations = {
        theo-desktop = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./systems/desktop/configuration.nix
            ./systems/desktop/mount-hdd.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useUserPackages = true;
                useGlobalPkgs = true;
                extraSpecialArgs = { inherit inputs; };
                sharedModules = [ spicetify-nix.homeManagerModules.default ];
                users.theo = ./user/home.nix;
                backupFileExtension = "backup";
              };
            }
          ];
        };
        theo-rpi = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          modules = [
            nixos-hardware.nixosModules.raspberry-pi-3
            ./systems/pihole/configuration.nix
          ];
        };
      };
      homeConfigurations = {
        "dotfiles-linux" = home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            system = "x86_64-linux";
            config.allowUnfree = true;
          };
          extraSpecialArgs = { inherit inputs; };
          modules = [
            ./user/home.nix
            spicetify-nix.homeManagerModules.default
          ];
        };
        "dotfiles-mac" = home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            system = "aarch64-darwin";
            config.allowUnfree = true;
          };
          extraSpecialArgs = { inherit inputs; };
          modules = [
            ./user/home.nix
            spicetify-nix.homeManagerModules.default
          ];
        };
      };
    };
}
