{ pkgs, ... }:
pkgs.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "lighthouse";
  version = "0.12.10";

  src = pkgs.fetchFromGitHub {
    owner = "matty";
    repo = "lighthouse-rs";
    rev = "5a5dd10f260e7a3e51fe570b6948754ed410ba03";
    hash = "sha256-u/ya5EMxjuwwzR6mTanJaThft0Uou+zMXU0jkZzVcv8=";
  };

  cargoHash = "sha256-vSf0A2TdkhC/diBrAQPyIoFCSqoj8bio3APbt6LmOeU=";

  nativeBuildInputs = with pkgs; [ pkg-config ];
  buildInputs = with pkgs; [ dbus glib  gtk3.dev webkitgtk_4_1];
})
