{ pkgs, ... }:
pkgs.buildNpmPackage {
  pname = "sophia-banner-html";
  version = "0.1.0";

  src = pkgs.fetchgit {
    url = "https://xn--55q89qy6p.com/Soph/SophiaBanner.git";
    rev = "086d96664407631806db59cb3cfa74c58aa4c409";
    hash = "sha256-mmP4PBxoSWfy7fOKNSo2ghIvesUf71atZU+aWTAAtvY=";
  };

  installPhase = ''
    mkdir -p $out
    cp -r dist/* $out
  '';

  npmDepsHash = "sha256-J4ep81iVEzbZ8LcI7kw4oLltfvzZpP3iqn1YmvOXUPo=";
}
