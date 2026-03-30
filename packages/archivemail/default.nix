{ pkgs, ... }:
pkgs.python2.pkgs.buildPythonPackage {
  pname = "archivemail";
  version = "0.9.0";

  patches = [ ./remove-man-output.patch ];

  src = pkgs.fetchgit {
    url = "https://xn--55q89qy6p.com/Soph/archivemail.git";
    rev = "v0_9_0";
    hash = "sha256-Lyrp88lhBLmuz5UK76iQo5X/+VeFR1XXys7RnWDGNpg=";
  };
}
