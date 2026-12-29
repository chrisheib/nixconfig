# Agent notes

## Environment
- The built-in `grep` and `glob` tools segfault on this machine; use shell `grep`/`ls`.
- `lsusb` and `strings` are not on PATH; read `/sys/bus/usb/devices`, or `nix shell nixpkgs#binutils`.
- `sudo` does not work from the agent shell ("no new privileges"); ask the user to rebuild.
- `/etc/nixos` is this repo. The user rebuilds with the `nrs "<message>"` alias, which commits and pushes.
- Verify without switching: `nix eval --impure --raw .#nixosConfigurations.nixos.config.system.build.toplevel.drvPath`.
- New files need `git add -N` before the flake can see them.

- The agent sandbox sees a trimmed `/etc`. For `scanimage`, set `SANE_CONFIG_DIR=/run/current-system/etc/sane.d`,
  `LD_PRELOAD=<libredirect>/lib/libredirect.so` and `NIX_REDIRECTS=/etc/opt=/run/current-system/etc/opt`.
- `systemctl --user` and `journalctl --user` do work.

## Scanner (Brother ADS-1300, 04f9:0706)
- Setup lives in `modules/brother-scanner.nix`; needs brscan5, it is not driverless (vendor-specific USB interfaces).
- Upload target: ssh alias `minischiff`, `/home/schiff/docker/paperless/consume`.
- `systemd-run --user --wait --pipe -- <cmd>` runs with the real `/etc`; wrap in `bwrap --dev-bind / /`
  plus extra `--bind`s to test config changes without rebuilding (ssh breaks inside bwrap).
- `strace` and `bubblewrap` need the `^out` output: `nix build --print-out-paths nixpkgs#strace^out`.
- USB captures (`usbmon`) need root, so the user has to run them.
- Load sheets face down, top edge first; otherwise scans come out upside down.
- `brscan-skey` ignores the ADS-1300 without a plaintext model entry (added by the module). With it, the daemon
  polls the scanner (vendor request `c0 03`, reply `05 10 03 00 00`), but keys 1-3 still blink orange and the
  reply never changes. Keys likely need assigning via Brother Remote Setup / iPrint&Scan (Windows/macOS); untested.
