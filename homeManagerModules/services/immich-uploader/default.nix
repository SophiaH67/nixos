{
  config,
  lib,
  pkgs,
  nixos-config,
  ...
}:
{
  options.sophices.immich-uploader.enable = lib.mkEnableOption "Soph Immich Uploader";
  options.sophices.immich-uploader.folders = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "The folders to upload to immich (recursively).";
  };

  config = lib.mkIf config.sophices.immich-uploader.enable {

    systemd.user.tmpfiles.rules = [
      "L+ ${config.xdg.configHome}/immich/auth.yml  - - - - ${
        nixos-config.age.secrets."immich-auth.yml".path
      }"
    ];
    systemd.user.services.immich-uploader = {
      Unit = {
        Description = "Upload and monitor some folders to immich.";
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
      Service = {
        ExecStart = pkgs.writeShellScript "immich-uploader" ''
          ${lib.getExe pkgs.immich-cli} upload --visibility archive -r --watch ${lib.strings.join " " config.sophices.immich-uploader.folders}
        '';
      };
    };
    systemd.user.services.immich-zv-e10-ingest = {
      Unit = {
        Description = "Ingest zv-e10 images";
        Requires = "run-media-sophia-7148\\x2d8B29.mount";
        After = "run-media-sophia-7148\\x2d8B29.mount";
      };
      Install = {
        WantedBy = [ "run-media-sophia-7148\\x2d8B29.mount" ];
      };
      Service = {
        Type = "oneshot";
        Environment = [
          "PATH=${
            lib.makeBinPath (
              with pkgs;
              [
                findutils
                gnugrep
                coreutils
                imagemagick
                immich-cli
                libnotify
              ]
            )
          }"
        ];
        ExecStart = pkgs.writeShellScript "immich-zv-e10-ingest" (builtins.readFile ./ingest-zv-e10.sh);
      };
    };
  };
}
