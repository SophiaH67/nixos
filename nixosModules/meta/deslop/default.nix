{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.soph.deslop.enable = lib.mkEnableOption "Soph best effort to deslop OS";

  config = lib.mkIf config.soph.deslop.enable {
    nixpkgs.overlays = [
      (final: prev: {
        # They managed to vibeslop away their database.. Idiots
        pocket-id = pkgs.callPackage ./pocket-id.nix { };
        rsync-good = pkgs.callPackage ./rsync.nix { };
      })
    ];
  };
}
