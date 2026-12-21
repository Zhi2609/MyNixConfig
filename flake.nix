{
  description = "NixOS - MSI Katana 15 B13V | Gaming + Híbrido NVIDIA";

  inputs = {
    # Base del sistema y hardware
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    # Gestor de entorno de usuario
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Módulos y utilidades externas
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    twintail-nix = {
      url = "github:madebycli/twintail-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-craftapps = {
      url = "github:olafkfreund/nix-craftapps";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixos-hardware, home-manager, chaotic, twintail-nix, nix-craftapps, ... } @ inputs: {
    nixosConfigurations.Suisei = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };

      modules = [
        # --- Configuración base del sistema ---
        ./hardware-configuration.nix
        ./configuration.nix

        # --- Hardware específico (MSI / Intel Laptop) ---
        nixos-hardware.nixosModules.common-cpu-intel
        nixos-hardware.nixosModules.common-pc-laptop
        nixos-hardware.nixosModules.common-pc-laptop-ssd

        # --- Módulos externos ---
        chaotic.nixosModules.default

        twintail-nix.nixosModules.default
        {
          programs.twintaillauncher.enable = true;
        }

        nix-craftapps.nixosModules.default
        {
          programs.craftapps = {
            enable = true;
            apps = {
              deckcraft.enable = true;
              gridcraft.enable = true;
              pdfcraft.enable = true;
              wordcraft.enable = true;
            };
          };
        }

        # --- Home Manager ---
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "backup";
            extraSpecialArgs = { inherit inputs; };
            users.zhi = import ./home.nix;
          };
        }
      ];
    };
  };
}
