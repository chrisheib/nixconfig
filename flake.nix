{
  description = "NixOS configuration (flake) for stschiff";

  inputs = {
    # nixpkgs.url = "https://flakehub.com/f/DeterminateSystems/nixpkgs-weekly/0.1";
    nixpkgs.url = "tarball+https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
    flake-utils.url = "github:numtide/flake-utils";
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
            inherit pkgsForModules maccel;
          };

          modules = [
            ./configuration.nix
            ./modules/maccel.nix
            { disabledModules = [ "programs/openlogi.nix" ]; }
            openlogi.nixosModules.default
            # preload-ng.nixosModules.default
            # {
            #   services.preload-ng.enable = true;
            # }
          ];
        };
      };
    };
}
