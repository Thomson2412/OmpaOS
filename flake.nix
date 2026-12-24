{
  description = "OmpaOS - best simple OS for the Ompas";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    disko = {
      url = "github:nix-community/disko/v1.13.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      disko,
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      ompaos = self.nixosConfigurations.ompaos;
    in
    {
      nixosConfigurations = {
        # The installed system.
        ompaos = nixpkgs.lib.nixosSystem {
          modules = [
            { nixpkgs.hostPlatform = system; }
            disko.nixosModules.disko
            ./hosts/ompaos
          ];
        };

        # Bootable USB stick that can install the system above, offline.
        installer = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit ompaos; };
          modules = [
            { nixpkgs.hostPlatform = system; }
            ./installer
          ];
        };
      };

      packages.${system} = {
        # nix build .#iso
        iso = self.nixosConfigurations.installer.config.system.build.isoImage;
        default = self.packages.${system}.iso;
      };

      formatter.${system} = pkgs.nixfmt-tree;
    };
}
