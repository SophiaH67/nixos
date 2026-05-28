{ pkgs, lib, ... }:
{
  networking.hostName = "roboco";
  networking.domain = "dev";

  microvm.mem = 3072;
  microvm.vcpu = 4;

  soph.microvm = {
    enable = true;
    cid = 20;
    storage = 8192;

    nginx = {
      enable = true;
      private = true;
      privateClientId = "77b20d53-938b-4de2-99df-2bd2bd63d751";
      virtualHosts = {
        "qbittorrent.roboco.dev" = {
          locations = {
            "/" = {
              proxyPass = "http://127.0.0.1:8080";
            };
          };
        };

        "sonarr.roboco.dev" = {
          locations = {
            "/" = {
              return = "200 'Harooobooooo~'";
            };
          };
        };

        "radarr.roboco.dev" = {
          locations = {
            "/" = {
              return = "200 'Harooobooooo~'";
            };
          };
        };

        "roboco.dev" = {
          locations = {
            "/" = {
              return = "200 'Harooobooooo~'";
            };
          };
        };
      };
    };
  };

  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
    autoPrune.enable = true;
    storageDriver = "overlay2";
    daemon.settings.data-root = lib.mkForce "/persist/docker";
  };

  systemd.services.docker-compose-up = {
    description = "Run docker compose up with a compose file";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${lib.getExe pkgs.docker-compose} -f /Fuwawa/config/docker-compose/qbittorrent/docker-compose.yml up -d";
      RemainAfterExit = "yes";
    };
    wantedBy = [ "multi-user.target" ];
  };

  microvm.shares = [
    {
      source = "/Fuwawa/config/docker-compose/qbittorrent";
      mountPoint = "/Fuwawa/config/docker-compose/qbittorrent";
      tag = "config-qbittorrent";
      proto = "virtiofs";
    }

    {
      source = "/Fuwawa/appdata/qbit";
      mountPoint = "/Fuwawa/appdata/qbit";
      readOnly = true;
      tag = "appdata-qbit";
      proto = "virtiofs";
    }
    {
      source = "/Fuwawa/appdata/qbit2";
      mountPoint = "/Fuwawa/appdata/qbit2";
      tag = "appdata-qbit2";
      proto = "virtiofs";
    }

    {
      source = "/Fuwawa/media/torrents";
      mountPoint = "/Fuwawa/media/torrents";
      tag = "media-torrents";
      proto = "virtiofs";
    }
    {
      source = "/mnt/user/media/torrents";
      mountPoint = "/mnt/user/media/torrents";
      readOnly = true;
      tag = "user-media-torrents";
      proto = "virtiofs";
    }
  ];
}
