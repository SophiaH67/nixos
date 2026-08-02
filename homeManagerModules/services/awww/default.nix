{
  config,
  lib,
  pkgs,
  nixos-config,
  ...
}:
{
  options.sophices.awww.enable = lib.mkEnableOption "Soph Awww";

  config = lib.mkIf config.sophices.awww.enable {
    home.packages = with pkgs; [
      (writeScriptBin "soph-awwwd" ''
        ${lib.getExe' awww "awww-daemon"} --no-cache &
        echo "Waiting on sock"
        ${lib.getExe' pkgs.inotify-tools "inotifywait"} -e create --include $WAYLAND_DISPLAY-awww-daemon.sock /run/user/$UID
        echo "Done waiting on sock"
        ${lib.getExe' awww "awww"} img --transition-type none ${nixos-config.sophrams.wallpaper.file}
      '')
      awww
    ];

    services.darkman.darkModeScripts.aww = ''
      WAYLAND_DISPLAY=wayland-1 ${lib.getExe pkgs.awww} img ${nixos-config.sophrams.wallpaper.file-dark}
    '';

    services.darkman.lightModeScripts.aww = ''
      WAYLAND_DISPLAY=wayland-1 ${lib.getExe pkgs.awww} img ${nixos-config.sophrams.wallpaper.file}
    '';
  };
}
