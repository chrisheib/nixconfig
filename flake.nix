{
  description = "NixOS configuration (flake) for stschiff";

  inputs = {
    # nixpkgs.url = "https://flakehub.com/f/DeterminateSystems/nixpkgs-weekly/0.1";
    nixpkgs.url = "tarball+https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
    flake-utils.url = "github:numtide/flake-utils";
    firefox-beta = {
      url = "github:nix-community/flake-firefox-nightly";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # preload-ng.url = "github:miguel-b-p/preload-ng";
    maccel.url = "github:chrisheib/maccel/fix/nixos-kernel-module-install";
    openlogi = {
      url = "github:AprilNEA/OpenLogi?dir=packaging";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      # self,
      # preload-ng,
      firefox-beta,
      maccel,
      nixpkgs,
      openlogi,
      ...
    }:
    let
      # preconfigured pkgs you want modules to use
      pkgsForModules = import nixpkgs {
        config = (import ./nixpkgs-config.nix);
      };
    in
    {
      nixosConfigurations = {
        nixos = nixpkgs.lib.nixosSystem {

          # Make pkgsForModules available to modules as an extra arg.
          # Do NOT try to set nixpkgs.pkgs here.
          specialArgs = {
            inherit pkgsForModules firefox-beta maccel openlogi;
          };

          modules = [
            ./configuration.nix
            ./modules/maccel.nix
            ./modules/openlogi.nix
            # preload-ng.nixosModules.default
            # {
            #   services.preload-ng.enable = true;
            # }
          ];
        };
      };
    };
}
