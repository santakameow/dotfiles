{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";

    ph.url = "github:sleroq/proxy-helper";
    ph.inputs.nixpkgs.follows = "nixpkgs";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    nixos-facter-modules.url = "github:numtide/nixos-facter-modules";

    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    sakanotifybot.url = "github:santakameow/sakanotifybot";
    sakanotifybot.inputs.nixpkgs.follows = "nixpkgs";

    helium = {
      url = "github:ominit/helium-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    luciole.url = "github:noctalia-dev/luciole/cachix";
  };

  outputs = inputs@{
    nixpkgs,
    disko,
    nixos-facter-modules,
    agenix,
    home-manager,
    sakanotifybot,
    helium,
    ...
  }:
  let
    # The machine doing the build needs the cache, not just the target.
    noctaliaCache = {
      nix.settings = {
        extra-substituters = [ "https://noctalia.cachix.org" ];
        extra-trusted-public-keys = [
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
      };
    };
  in {
    nixosConfigurations = {
      pillow = nixpkgs.lib.nixosSystem {
        modules = [ ./hosts/pillow ];
      };
      freya = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          disko.nixosModules.disko
          noctaliaCache
          home-manager.nixosModules.home-manager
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
          inputs.ph.nixosModules.default
          noctaliaCache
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
  };
}
