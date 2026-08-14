{
  config,
  lib,
  nixos-config,
  pkgs,
  ...
}:
{
  options.soph.music.enable = lib.mkEnableOption "Soph Homemanager Music";
  options.soph.music.ssh.enable = lib.mkOption {
    type = lib.types.bool;
    default = nixos-config.sophices.isla.enable;
    description = "Soph Homemanager Music Ssh Mount";
  };
  options.soph.music.ssh.user = lib.mkOption {
    type = lib.types.str;
    default = "sophia";
    description = "Soph Homemanager Music Ssh Mount";
  };

  config = lib.mkIf config.soph.music.enable {
    services.mpd = {
      enable = true;
      network.startWhenNeeded = true;
      musicDirectory = "${config.home.homeDirectory}/Music";
      extraConfig = ''
        audio_output {
          type   "fifo"
          name   "my_fifo"
          path   "/tmp/mpd.fifo"
          format "44100:16:2"
        }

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

    home.packages =
      with pkgs;
      [
        cava
      ]
      ++ (lib.optional config.soph.music.ssh.enable pkgs.sshfs);

    systemd.user.mounts = lib.mkIf config.soph.music.ssh.enable {
      "home-sophia-Music" = {
        Unit.Description = "SSHFS for mococo Music";
        Install.WantedBy = [ "default.target" ];
        Mount = {
          What = "${config.soph.music.ssh.user}@mococo:/Fuwawa/home/sophia/Music";
          Where = "${config.home.homeDirectory}/Music";
          Type = "fuse.sshfs";
          Options = "_netdev,idmap=user,x-systemd-automount";
        };
      };
    };

    systemd.user.services."mpd".Unit = lib.mkIf config.soph.music.ssh.enable {
      RequiresMountsFor = [
        "${config.home.homeDirectory}/Music"
      ];
      Requires = [
        "pipewire.service"
        "home-sophia-Music.mount"
      ];
    };
  };
}
