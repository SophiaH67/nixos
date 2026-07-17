{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  options.soph.comms.enable = lib.mkEnableOption "Soph Communication Things";

  config = lib.mkIf config.soph.comms.enable {
    sophrams.signal.enable = lib.mkDefault true;

    environment.systemPackages = with pkgs; [
      fluffychat
    ];

    programs.calls.enable = true;

    nixpkgs.overlays = [
      (final: prev: {
        vesktop = inputs.nixpkgs-master.legacyPackages.${pkgs.stdenv.hostPlatform.system}.vesktop;
      })
    ];
  };
}
