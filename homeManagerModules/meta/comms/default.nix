{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.soph.comms.enable = lib.mkEnableOption "Soph Comms";

  config = lib.mkIf config.soph.comms.enable {
    sophrams.email.enable = lib.mkDefault true;

    home.packages = with pkgs; [ dino ];
  };
}
