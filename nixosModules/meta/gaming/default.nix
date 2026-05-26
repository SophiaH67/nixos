{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.soph.gaming.enable = lib.mkEnableOption "Soph Gaming Stuff";

  config = lib.mkIf config.soph.gaming.enable {
    sophrams.steam.enable = lib.mkDefault true;
  };
}
