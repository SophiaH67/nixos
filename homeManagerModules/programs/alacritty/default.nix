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
      package = pkgs.alacritty.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          (builtins.fetchurl {
            url = "https://patch-diff.githubusercontent.com/raw/alacritty/alacritty/pull/8752.patch";
            sha256 = "sha256-mozDdo0NKHJH+JYnovAFmSOvquPvfgOS+1c31taBMBU=";
          })
        ];
      });
      settings =
        { }
        // (lib.trivial.importTOML (
          pkgs.runCommandNoCC "darkifiedDuskFox"
            {
              src = builtins.fetchurl {
                url = "https://raw.githubusercontent.com/alacritty/alacritty-theme/refs/heads/master/themes/duskfox.toml";
                sha256 = "sha256-SCQ1/r6l3TNvmeY6Al+tMtW0IGaZ13/6hlKIr8OcFKI=";
              };
              buildInputs = with pkgs; [ gnused ];
            }
            ''
              sed 's/colors/colors_dark/' $src > $out
            ''
        ));
      theme = "dawnfox"; # TODO: duskfox for dark
      # Okay dev said fuck you to dark mode. My idea:
      # - Apply patch from https://github.com/alacritty/alacritty/pull/8752
      #   and create a small derivation to download "duskfox" and replace
      #   colors with colors_dark :D
    };
  };
}
