{
  lib,
  config,
  nixos-config,
  ...
}:
{
  options.sophrams.sway.enable = lib.mkOption {
    type = lib.types.bool;
    default = nixos-config.sophrams.sway.enable;
    description = "Soph Sway";
  };

  config = lib.mkIf config.sophrams.sway.enable {
    wayland.windowManager.sway = {
      enable = true;
      package = null;
      config = {
        modifier = "Mod4";
        terminal = lib.getExe config.programs.kitty.package;
        startup = [
          {
            command = "soph-awwwd";
            always = true;
          }
        ];
      };
      extraConfig = ''
        blur enable
        blur_passes 3
        blur_contrast 0.9

        shadows enable
        shadow_blur_radius 35
        shadow_color #0000007F

        gaps inner 8
      '';
    };
  };
}
