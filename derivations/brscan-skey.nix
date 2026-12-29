# Brother's daemon that listens for the scan button on the device.
{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  libusb-compat-0_1,
  sane-backends,
  # program started for every scan button action
  onButton,
}:

stdenv.mkDerivation rec {
  pname = "brscan-skey";
  version = "0.3.6-0";

  src = fetchurl {
    url = "https://download.brother.com/welcome/dlf006652/brscan-skey-${version}.amd64.deb";
    hash = "sha256-JrSA50emFZLkAez5AP0i3mm8aAy4ChMOei6GZRgM83w=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
  ];
  buildInputs = [ sane-backends ];
  # dlopen'ed by brscan-skey-exe
  runtimeDependencies = [ libusb-compat-0_1 ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r opt $out/
    cat > $out/opt/brother/scanner/brscan-skey/brscan-skey.config <<EOF
    password=
    IMAGE="${onButton}"
    OCR="${onButton}"
    EMAIL="${onButton}"
    FILE="${onButton}"
    SEMID=b
    EOF

    runHook postInstall
  '';

  meta = {
    description = "Brother scan-key-tool";
    homepage = "https://support.brother.com";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
  };
}
