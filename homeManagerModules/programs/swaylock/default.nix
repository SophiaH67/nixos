{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophrams.swaylock.enable = lib.mkEnableOption "Soph Swaylock";

  config = lib.mkIf config.sophrams.swaylock.enable {
    programs.swaylock = {
      enable = true;
      settings = {
        color = "808080";
        font-size = 24;
        indicator-idle-visible = false;
        indicator-radius = 100;
        line-color = "ffffff";
        show-failed-attempts = true;
      };
    };
  };
}
