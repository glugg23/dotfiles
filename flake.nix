{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager-unstable = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # TODO: Move this to a private git repo
    secrets = {
      url = "path:/home/max/secrets";
      flake = false;
    };
  };
  outputs =
    inputs@{
      disko,
      home-manager,
      home-manager-unstable,
      nix-darwin,
      nixos-hardware,
      nixpkgs,
      nixpkgs-darwin,
      nixpkgs-unstable,
      secrets,
      self,
      sops-nix,
      ...
    }:
    {
      packages.x86_64-linux.default = self.nixosConfigurations.iso.config.system.build.isoImage;

      nixosConfigurations.nixos-desktop = nixpkgs-unstable.lib.nixosSystem {
        modules = [
          disko.nixosModules.disko
          ./modules/hosts/nixos-desktop/configuration.nix
          home-manager-unstable.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "bak";
              users.max = ./modules/hosts/nixos-desktop/home.nix;
            };
          }
        ];
      };

      nixosConfigurations.nixos-laptop = nixpkgs-unstable.lib.nixosSystem {
        modules = [
          ./modules/hosts/nixos-laptop/configuration.nix
          home-manager-unstable.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "bak";
              users.max = ./modules/hosts/nixos-laptop/home.nix;
            };
          }
          nixos-hardware.nixosModules.framework-amd-ai-300-series
        ];
      };

      nixosConfigurations.homeserver = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit secrets; };
        modules = [
          disko.nixosModules.disko
          sops-nix.nixosModules.sops
          ./modules/hosts/homeserver/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "bak";
              users.max = ./modules/hosts/homeserver/home.nix;
            };
          }
        ];
      };

      nixosConfigurations.iso = nixpkgs.lib.nixosSystem {
        modules = [
          ./modules/hosts/iso/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              users.nixos = ./modules/hosts/iso/home.nix;
            };
          }
        ];
      };

      nixosConfigurations.nixos-vm = nixpkgs.lib.nixosSystem {
        modules = [
          disko.nixosModules.disko
          ./modules/hosts/nixos-vm/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "bak";
              users.max = ./modules/hosts/nixos-vm/home.nix;
            };
          }
        ];
      };

      formatter.x86_64-linux = nixpkgs-unstable.legacyPackages.x86_64-linux.nixfmt-tree;
      formatter.aarch64-darwin = nixpkgs-darwin.legacyPackages.aarch64-darwin.nixfmt-tree;
    };
}
