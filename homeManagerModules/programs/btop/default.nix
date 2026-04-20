{
  config,
  lib,
  ...
}:
{
  options.sophrams.btop.enable = lib.mkEnableOption "Soph Btop";

  config = lib.mkIf config.sophrams.btop.enable {
    programs.btop = {
      enable = true;
      settings = {
        freq_mode = "average";
      };
    };
  };
}
