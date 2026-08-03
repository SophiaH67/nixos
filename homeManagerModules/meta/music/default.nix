{
  config,
  lib,
  ...
}:
{
  options.soph.music.enable = lib.mkEnableOption "Soph Homemanager Music";

  config = lib.mkIf config.soph.music.enable {
    services.mpd = {
      enable = true;
      network.startWhenNeeded = true;
      musicDirectory = "${config.home.homeDirectory}/Music";
      extraConfig = ''
        audio_output {
          type            "pipewire"
          name            "PipeWire output"
        }
      '';
    };

    programs.rmpc = {
      enable = true;
      config = builtins.readFile ./rmpc-config;
    };

    services.mpd-mpris.enable = true;
  };
}
