{
  config,
  lib,
  ...
}:
{
  options.soph.comms.enable = lib.mkEnableOption "Soph Comms";

  config = lib.mkIf config.soph.comms.enable {
    sophrams.email.enable = lib.mkDefault true;
  };
}
