{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophrams.alacritty.enable = lib.mkEnableOption "Soph Alacritty";

  config = lib.mkIf config.sophrams.alacritty.enable {
    programs.alacritty = {
      enable = true;
      theme = null;
      settings = {
        general.import = [ "${config.xdg.configHome}/alacritty/_theme.toml" ];

        keyboard.bindings = [
          {
            key = "Backspace";
            mods = "Control";
            chars = "\\u0017";
          }
        ];
      };
    };

    xdg.configFile."alacritty/_theme.toml" = {
      source = "${pkgs.alacritty-theme}/share/alacritty-theme/dawnfox.toml";
      force = false;
    };

    services.darkman.darkModeScripts.alacritty = ''
      ln -fs ${pkgs.alacritty-theme}/share/alacritty-theme/duskfox.toml ${config.xdg.configHome}/alacritty/_theme.toml
    '';

    services.darkman.lightModeScripts.alacritty = ''
      ln -fs ${pkgs.alacritty-theme}/share/alacritty-theme/dawnfox.toml ${config.xdg.configHome}/alacritty/_theme.toml
    '';
  };
}
