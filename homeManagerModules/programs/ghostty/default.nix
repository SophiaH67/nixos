{
  config,
  lib,
  ...
}:
{
  options.sophrams.ghostty.enable = lib.mkEnableOption "Soph Ghostty";

  config = lib.mkIf config.sophrams.ghostty.enable {
    xdg.terminal-exec = {
      enable = true;
      settings = {
        default = [
          "com.mitchellh.ghostty.desktop"
        ];
      };
    };

    programs.ghostty = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        theme = "light:Bluloco Light,dark:Bluloco Dark";
      };
    };

    home.sessionVariables = {
      TERMINAL = "ghostty";
    };
  };
}
