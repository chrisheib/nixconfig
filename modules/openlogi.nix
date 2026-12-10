{ openlogi, pkgs, ... }:
{
  imports = [ openlogi.nixosModules.default ];
  disabledModules = [ "programs/openlogi.nix" ];

  programs.openlogi = {
    enable = true;
    launchAtLogin = true;
    package = openlogi.packages.${pkgs.stdenv.hostPlatform.system}.openlogi.overrideAttrs (
      old: {
        buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.zstd ];
      }
    );
  };
}
