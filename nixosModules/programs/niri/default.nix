{
  config,
  lib,
  ...
}:
{
  options.sophrams.niri.enable = lib.mkEnableOption "Soph Niri";

  config = lib.mkIf config.sophrams.niri.enable {
    programs.niri = {
      enable = true;

      useNautilus = true;
    };
  };
}
