{
  config,
  lib,
  ...
}:
{
  options.sophrams.alacritty.enable = lib.mkEnableOption "Soph Alacritty";

  config = lib.mkIf config.sophrams.alacritty.enable {
    programs.alacritty = {
      enable = true;
      theme = "dawnfox"; # TODO: duskfox for dark
    };
  };
}
