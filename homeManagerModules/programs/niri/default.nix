{
  config,
  lib,
  nixos-config,
  pkgs,
  ...
}:
{
  options.sophrams.niri.enable = lib.mkOption {
    type = lib.types.bool;
    default = nixos-config.sophrams.niri.enable;
    description = "Soph Niri";
  };

  config = lib.mkIf config.sophrams.niri.enable {
    sophrams.alacritty.enable = true;
    sophices.awww.enable = true;
    home.packages = with pkgs; [
      playerctl
      brightnessctl
    ];
    home.file.".config/niri/config.kdl" = {
      source = ./config.kdl;
      force = true;
    };
  };
}
