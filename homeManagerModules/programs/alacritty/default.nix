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
      package = pkgs.alacritty-graphics;
      settings = {
        general.import = [ "${config.xdg.configHome}/alacritty/_theme.toml" ];

        keyboard.bindings = [
          {
            key = "Backspace";
            mods = "Control";
            # https://github.com/molarmanful/nix-cfg/blob/master/modules/wrappers/alacritty/default.nix#L98
            chars = builtins.fromJSON ''"\u0017"'';
          }
        ];
      };
    };

    home.activation.createAlacrittyThemeIfNotExistant = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      mkdir -p "${config.xdg.configHome}/alacritty/"
      if [ ! -f "${config.xdg.configHome}/alacritty/_theme.toml" ]; then
        mkdir -p "${config.xdg.configHome}/alacritty"
        ln -s "${pkgs.alacritty-theme}/share/alacritty-theme/dawnfox.toml" "${config.xdg.configHome}/alacritty/_theme.toml";
      fi
    '';

    services.darkman.darkModeScripts.alacritty = ''
      ln -fs ${pkgs.alacritty-theme}/share/alacritty-theme/duskfox.toml ${config.xdg.configHome}/alacritty/_theme.toml
    '';

    services.darkman.lightModeScripts.alacritty = ''
      ln -fs ${pkgs.alacritty-theme}/share/alacritty-theme/dawnfox.toml ${config.xdg.configHome}/alacritty/_theme.toml
    '';
  };
}
