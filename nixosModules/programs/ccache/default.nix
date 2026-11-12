{
  config,
  lib,
  ...
}:
{
  options.sophrams.ccache.enable = lib.mkEnableOption "Soph Ccache";

  config = lib.mkIf config.sophrams.ccache.enable {
    programs.ccache.enable = true;

    nix.settings.extra-sandbox-paths = [ config.programs.ccache.cacheDir ];

    systemd.tmpfiles.settings = {
      "10-ccache".${config.programs.ccache.cacheDir}.d = {
        user = "root";
        group = "nixbld";
        mode = "0770";
      };
    };
  };
}
