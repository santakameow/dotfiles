{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    nixos-facter-modules.url = "github:numtide/nixos-facter-modules";

    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    sakanotifybot.url = "github:santakameow/sakanotifybot";
    sakanotifybot.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{
    nixpkgs,
    disko,
    nixos-facter-modules,
    agenix,
    home-manager,
    sakanotifybot,
    ...
  }: {
    nixosConfigurations = {
      freya = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          disko.nixosModules.disko
          ./hosts/freya
          nixos-facter-modules.nixosModules.facter {
            config.facter.reportPath = ./hosts/freya/facter.json;
          }
          agenix.nixosModules.default
        ];
      };
      akane = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          disko.nixosModules.disko
          agenix.nixosModules.default
          ./hosts/akane
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = { inherit inputs; };
              users.sakanai = ./home;
            };
          }
        ];
      };
    };
    homeConfigurations.sakanai = home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      extraSpecialArgs = { inherit inputs; };
      modules = [
        ./home
      ];
    };
  };
}
