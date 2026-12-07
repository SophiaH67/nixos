{ pkgs, lib, ... }:
pkgs.openssh.overrideAttrs (prev: {
  src = pkgs.fetchFromGitHub {
    owner = "openssh";
    repo = "openssh-portable";
    rev = "0b7ebf7749a68badb2ef4f85ee7d645780d9ef2d";
    fetchSubmodules = false;
    hash = "sha256-MjNKISWBNtK32RvRz8M3FFmAZjBdPd1jxyOo9iFPk3Q=";
  };

  patches = lib.lists.filter (
    p:
    (toString p)
    != "/nix/store/yypdzaqxhlsk0xd42p7rib6vnm6szddd-openssh-auth-passwd-include-stdlib.patch"
  ) prev.patches;
})
