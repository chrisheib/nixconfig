# Brother ADS-1300 (USB document scanner) with a "quickscan to paperless" action.
{ pkgs, ... }:
let
  quickscan = pkgs.writeShellApplication {
    name = "quickscan";
    runtimeInputs = with pkgs; [
      coreutils
      gawk
      gnugrep
      gnused
      imagemagick
      img2pdf
      libnotify
      openssh
      sane-backends
      util-linux
    ];
    text = builtins.readFile ../scripts/quickscan.sh;
  };

  quickscanDesktop = pkgs.makeDesktopItem {
    name = "quickscan";
    desktopName = "Quickscan";
    comment = "Scan to ~/Documents/scan and paperless";
    exec = "${quickscan}/bin/quickscan";
    icon = "scanner";
    categories = [
      "Office"
      "Scanning"
    ];
  };

  brscan-skey = pkgs.callPackage ../derivations/brscan-skey.nix {
    onButton = "${quickscan}/bin/quickscan";
  };
in
{
  hardware.sane = {
    enable = true;
    brscan5.enable = true;
  };

  # The udev rules shipped by sane and brscan5 do not match this model.
  # Has to sort before 73-seat-late.rules for uaccess to work.
  services.udev.packages = [
    (pkgs.writeTextDir "lib/udev/rules.d/60-brother-ads1300.rules" ''
      SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="04f9", ATTR{idProduct}=="0706", MODE="0660", GROUP="scanner", ENV{libsane_matched}="yes", TAG+="uaccess"
    '')
  ];

  users.users.stschiff.extraGroups = [ "scanner" ];

  environment.systemPackages = [
    quickscan
    quickscanDesktop
    pkgs.simple-scan
  ];

  # brscan-skey only looks for its files in these fixed locations.
  systemd.tmpfiles.rules = [
    "L+ /opt/brother/scanner/brscan-skey - - - - ${brscan-skey}/opt/brother/scanner/brscan-skey"
    "L+ /opt/brother/scanner/brscan5/brsaneconfig5 - - - - ${pkgs.brscan5}/bin/brsaneconfig5"
  ];
  environment.etc."opt/brother/scanner/brscan-skey/brscan-snmp.cfg".source =
    "${brscan-skey}/opt/brother/scanner/brscan-skey/brscan-snmp.cfg";

  systemd.user.services.brscan-skey = {
    description = "Brother scan button listener";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    unitConfig.ConditionUser = "stschiff";
    path = with pkgs; [
      bash
      coreutils
      hostname
    ];
    restartTriggers = [ brscan-skey ];
    serviceConfig = {
      ExecStart = "/opt/brother/scanner/brscan-skey/brscan-skey-exe -f";
      Restart = "always";
      RestartSec = 5;
    };
  };
}
