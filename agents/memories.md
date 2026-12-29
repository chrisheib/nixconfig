# Agent notes

## Environment
- The built-in `grep` and `glob` tools segfault on this machine; use shell `grep`/`ls`.
- `lsusb` and `strings` are not on PATH; read `/sys/bus/usb/devices`, or `nix shell nixpkgs#binutils`.
- `sudo` does not work from the agent shell ("no new privileges"); ask the user to rebuild.
- `/etc/nixos` is this repo. The user rebuilds with the `nrs "<message>"` alias, which commits and pushes.
- Verify without switching: `nix eval --impure --raw .#nixosConfigurations.nixos.config.system.build.toplevel.drvPath`.
- New files need `git add -N` before the flake can see them.

## Scanner (Brother ADS-1300, 04f9:0706)
- Setup lives in `modules/brother-scanner.nix`; needs brscan5, it is not driverless (vendor-specific USB interfaces).
- Upload target: ssh alias `minischiff`, `/home/schiff/docker/paperless/consume`.
