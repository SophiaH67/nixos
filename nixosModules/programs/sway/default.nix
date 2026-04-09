{
  config,
  lib,
  ...
}:
{
  options.sophrams.sway.enable = lib.mkEnableOption "Soph Sway";

  config = lib.mkIf config.sophrams.sway.enable {
    programs.sway = {
      enable = true;
      wrapperFeatures = {
        base = true;
        gtk = true;
      };
    };
  };
}
