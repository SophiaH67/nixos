{
  config,
  lib,
  ...
}:
{
  options.sophices.darkman.enable = lib.mkEnableOption "Soph Darkman";

  config = lib.mkIf config.sophices.darkman.enable {
    services.darkman = {
      enable = true;
      settings = {
        lat = 48;
        lng = 11;
      };
    };
  };
}
