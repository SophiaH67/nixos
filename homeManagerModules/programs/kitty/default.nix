{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophrams.kitty.enable = lib.mkEnableOption "Soph Kitty";

  config = lib.mkIf config.sophrams.kitty.enable {
    programs.kitty = {
      # TODO: move to central lib for theming
      enable = true;
      font = {
        name = "CaskaydiaCove NF Regular";
        size = 11;
      };
      settings = {
        background_opacity = 0.6; # TODO: move to central lib for theming
      };
      themeFile = "CLRS";
      extraConfig = ''
        allow_remote_control yes
        include ${config.xdg.configHome}/kitty/_theme.conf
      '';
    };

    home.activation.createKittyThemeIfNotExistant = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ ! -f "${config.xdg.configHome}/kitty/_theme.conf" ]; then
        mkdir -p "${config.xdg.configHome}/kitty"
        ln -s "${pkgs.kitty-themes}/share/kitty-themes/themes/Catppuccin-Latte.conf" "${config.xdg.configHome}/kitty/_theme.conf";
      fi
    '';

    services.darkman.darkModeScripts.kitty = ''
      ln -fs ${pkgs.kitty-themes}/share/kitty-themes/themes/Catppuccin-Mocha.conf ${config.xdg.configHome}/kitty/_theme.conf
      pkill -USR1 -u $USER kitty || true
    '';

    services.darkman.lightModeScripts.kitty = ''
      ln -fs ${pkgs.kitty-themes}/share/kitty-themes/themes/Catppuccin-Latte.conf ${config.xdg.configHome}/kitty/_theme.conf
      pkill -USR1 -u $USER kitty || true
    '';
  };
}
