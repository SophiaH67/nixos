{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.soph.music.enable = lib.mkEnableOption "Soph Homemanager Music";

  config = lib.mkIf config.soph.music.enable {
    sophrams.rclone.enable = true;
    programs.rclone.remotes.ex-machina.mounts.music = {
      enable = true;
      mountPoint = "${config.home.homeDirectory}/Music";
      # All options taken from https://codeberg.org/alinarielle/rclone.nix/src/branch/mistress/rclone.nix
      # License compatibility: https://en.wikipedia.org/wiki/European_Union_Public_Licence -> AGPL
      # === START COPTPASTE ===
      options = {
        vfs-cache-mode = "full"; # cache everything
        vfs-cache-max-age = "off"; # dont remove stale objects from cache
        vfs-cache-min-free-space = "25G"; # make sure there is 25GB of storage available
        # on the disk used for caching
        vfs-cache-poll-interval = "5s"; # poll for new files every 5 seconds
        vfs-fast-fingerprint = "true"; # dont query slow file metadata for faster syncs,
        # is less accurate
        #vfs-read-ahead = ""; # extra read ahead over --buffer-size when using cache-mode full
        vfs-read-chunk-size = "4M"; # size of read-ahead chunks
        vfs-read-chunk-size-limit = "off";
        # if greater than --vfs-read-chunk-size,
        # double the chunk size after each chunk read,
        # until the limit is reached ('off' is unlimited)
        vfs-read-chunk-streams = "16"; # number of concurrent read ahead chunk downloads
        vfs-refresh = "true"; # refresh the directory cache recursively on mount
        links = "true"; # enable support for symlinks
        vfs-links = "true"; # enable support for symlinks in the VFS caching layer
        transfers = "4"; # the number of concurrent file uploads from cache
        #vfs-used-is-size = true; # may be very expensive
        # due to excessive API calls for rclone size in S3 backends
        vfs-write-back = "1s"; # time to write back files from cache after they have been used
        write-back-cache = "true"; # makes kernel buffer writes before sending them to rclone
        # without this, writethrough caching is used
        allow-non-empty = "true"; # allow mounting over a non-empty directory
        #allow-other = "false"; # dont allow other users to see this mount
        async-read = "true"; # use asyncronous reads
        attr-timeout = "1s";
        # cache file attributes for 1 second in the kernel
        # to avoid excessive callbacks to rclone
        default-permissions = "true"; # make kernel enforce access control using the file mode
        dir-cache-time = "5m0s"; # time to cache directories for
        poll-interval = "5s";
        # time to wait between polling for changes
        # must be smaller than dir-cache-time
        s3-directory-markers = "true";
      };
      # ===END OF COPYPASTE===
    };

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

    home.packages = with pkgs; [
      cava
      yt-dlp
      # https://github.com/NixOS/nixpkgs/issues/549635#issuecomment-5616848936
      (mixxx.overrideAttrs (old: {
        qtWrapperArgs = (old.qtWrapperArgs or [ ]) ++ [
          "--prefix"
          "XDG_DATA_DIRS"
          ":"
          "${gtk3}/share/gsettings-schemas/${gtk3.name}"
        ];
      }))
    ];

    systemd.user.services."mpd".Unit = {
      RequiresMountsFor = [
        "${config.home.homeDirectory}/Music"
      ];
      Requires = [
        "pipewire.service"
        "home-${config.home.username}-Music.mount"
      ];
    };
  };
}
