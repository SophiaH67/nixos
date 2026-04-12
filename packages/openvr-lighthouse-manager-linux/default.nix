{ pkgs, ... }:
pkgs.stdenv.mkDerivation rec {
  pname = "openvr-lighthouse-manager-linux";
  version = "f76afe94d2e19ee791903bafd36a1cd840e1b167";

  src = pkgs.fetchFromGitHub {
    owner = "xi-ve";
    repo = pname;
    rev = version;
    hash = "sha256-LK5uF7UTN5w1KSrx5ovODnhWI6nuRCvVGKFE0E0xL2U=";
  };

  # cmakeFlags = [ "-DOPENVR_INCLUDE_DIR=${pkgs.openvr}/include/openvr" ];
  patches = [ ./use-pkg-config-for-openvr.patch ];

  nativeBuildInputs = with pkgs; [
    pkg-config
    cmake
  ];
  buildInputs = with pkgs; [
    xorg.libX11.dev
    dbus
    bluez
    glfw
    openvr
  ];

  installPhase = ''
    install -D bin/lighthouse-manager $out/bin/lighthouse-manager
  '';
}
