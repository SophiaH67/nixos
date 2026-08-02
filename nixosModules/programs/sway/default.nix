{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophrams.sway.enable = lib.mkEnableOption "Soph Sway";

  config = lib.mkIf config.sophrams.sway.enable {
    programs.sway = {
      enable = true;
      package = pkgs.swayfx;
      wrapperFeatures = {
        base = true;
        gtk = true;
      };
    };
  };
}
