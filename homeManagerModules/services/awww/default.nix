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
    services.awww = {
      enable = true;
      extraArgs = [
        "--no-cache"
        "--layer"
        "bottom"
      ];
    };

    systemd.user.services.awww.Install.WantedBy = lib.mkForce [ ];

    services.darkman.darkModeScripts.aww = ''
      WAYLAND_DISPLAY=wayland-1 ${lib.getExe pkgs.awww} img ${nixos-config.sophrams.wallpaper.file-dark}
    '';

    services.darkman.lightModeScripts.aww = ''
      WAYLAND_DISPLAY=wayland-1 ${lib.getExe pkgs.awww} img ${nixos-config.sophrams.wallpaper.file}
    '';
  };
}
