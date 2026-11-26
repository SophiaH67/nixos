{ pkgs, lib, ... }:
{
  networking.hostName = "roboco";
  networking.domain = "dev";

  microvm.mem = 7 * 1024;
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

        "soulseek.roboco.dev" = {
          locations = {
            "/" = {
              proxyPass = "http://127.0.0.1:6080";
            };
          };
        };

        "jackett.roboco.dev" = {
          locations = {
            "/" = {
              proxyPass = "http://127.0.0.1:9117";
              extraConfig = ''
                proxy_read_timeout 1d;
                proxy_send_timeout 1d;
              '';
            };
          };
        };

        "sonarr.roboco.dev" = {
          locations = {
            "/" = {
              proxyPass = "http://127.0.0.1:8989";
              extraConfig = ''
                proxy_read_timeout 1d;
                proxy_send_timeout 1d;
              '';
            };
          };
        };

        "radarr.roboco.dev" = {
          locations = {
            "/" = {
              proxyPass = "http://127.0.0.1:7878";
              extraConfig = ''
                proxy_read_timeout 1d;
                proxy_send_timeout 1d;
              '';
            };
          };
        };

        "lidarr.roboco.dev" = {
          locations = {
            "/" = {
              proxyPass = "http://127.0.0.1:8686";
              extraConfig = ''
                proxy_read_timeout 1d;
                proxy_send_timeout 1d;
              '';
            };
          };
        };

        "roboco.dev" = {
          locations = {
            "/" = {
              proxyPass = "http://127.0.0.1:9999";
            };
          };
        };
      };
    };
  };

  sophices.docker.enable = true;
  virtualisation.docker.daemon.settings.data-root = lib.mkForce "/persist/docker";

  systemd.services.docker-compose-up = {
    description = "Run docker compose up with a compose file";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = pkgs.writeShellScript "docker-compose-up" ''
        ${lib.getExe pkgs.docker-compose} -f /Fuwawa/config/docker-compose/qbittorrent/docker-compose.yml pull
        ${lib.getExe pkgs.docker-compose} -f /Fuwawa/config/docker-compose/arr/docker-compose.yml pull
        ${lib.getExe pkgs.docker-compose} -f /Fuwawa/config/docker-compose/qbittorrent/docker-compose.yml up -d
        ${lib.getExe pkgs.docker-compose} -f /Fuwawa/config/docker-compose/arr/docker-compose.yml up -d
      '';
      RemainAfterExit = "yes";
    };
    wantedBy = [ "multi-user.target" ];
  };

  networking.extraHosts = ''
    127.0.0.1 jackett
  '';
  microvm.shares = [
    {
      source = "/Fuwawa/config/docker-compose/qbittorrent";
      mountPoint = "/Fuwawa/config/docker-compose/qbittorrent";
      readOnly = true;
      tag = "config-qbittorrent";
      proto = "9p";
    }
    {
      source = "/Fuwawa/config/docker-compose/arr";
      mountPoint = "/Fuwawa/config/docker-compose/arr";
      readOnly = true;
      tag = "config-arr";
      proto = "9p";
    }

    {
      source = "/Fuwawa/appdata/qbit";
      mountPoint = "/Fuwawa/appdata/qbit";
      readOnly = true;
      tag = "appdata-qbit";
      proto = "virtiofs";
    }
    {
      source = "/Fuwawa/appdata/sonarr";
      mountPoint = "/Fuwawa/appdata/sonarr";
      tag = "appdata-sonarr";
      proto = "virtiofs";
    }
    {
      source = "/Fuwawa/appdata/radarr";
      mountPoint = "/Fuwawa/appdata/radarr";
      tag = "appdata-radarr";
      proto = "virtiofs";
    }
    {
      source = "/Fuwawa/appdata/lidarr";
      mountPoint = "/Fuwawa/appdata/lidarr";
      tag = "appdata-lidarr";
      proto = "virtiofs";
    }
    {
      source = "/Fuwawa/appdata/qbit2";
      mountPoint = "/Fuwawa/appdata/qbit2";
      tag = "appdata-qbit2";
      proto = "virtiofs";
    }
    {
      source = "/Fuwawa/appdata/jackett";
      mountPoint = "/Fuwawa/appdata/jackett";
      tag = "appdata-jack";
      proto = "virtiofs";
    }

    {
      source = "/Fuwawa/media";
      mountPoint = "/Fuwawa/media";
      tag = "media-torrents";
      proto = "virtiofs";
    }
    {
      source = "/mnt/user/media";
      mountPoint = "/mnt/user/media";
      readOnly = true;
      tag = "user-media";
      proto = "9p";
    }
    {
      source = "/Fuwawa/appdata/soulseek";
      mountPoint = "/Fuwawa/appdata/soulseek";
      tag = "appdata-soulseek";
      proto = "9p";
    }
    {
      source = "/Fuwawa/home/sophia/sync/Tracks";
      mountPoint = "/Fuwawa/home/sophia/sync/Tracks";
      tag = "sync-tracks";
      proto = "9p";
    }
  ];
}
