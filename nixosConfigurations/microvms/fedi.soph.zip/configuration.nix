{ config, ... }:
{
  soph.microvm = {
    enable = true;
    cid = 28;

    varlibStorage = 32 * 1024; # for media and stuff as well
    nginx = {
      enable = true;
      iocaine.enable = false; # websockets
      virtualHosts = {
        "fedi.soph.zip" = {
          locations = {
            "/" = {
              proxyWebsockets = true;
              recommendedProxySettings = true;
              proxyPass = "http://127.0.0.1:${config.services.akkoma.settings.server.port}";
            };
          };
        };
      };
    };
  };

  services.nginx.clientMaxBodySize = "200m";

  microvm.vcpu = 4;
  microvm.mem = 2049;

  networking.hostName = "fedi";
  networking.domain = "soph.zip";

  services.postgresql = {
    enable = true;
  };

  services.akkoma = {
    enable = true;
    config = {
      ":pleroma" = {
        ":instance" = {
          name = "Soph's Akkoma";
          description = "More detailed description goes... wait.. oh! Hi! Good morning!";
          email = "admin@soph.zip";
          registration_open = false;
        };

        "Pleroma.Web.Endpoint" = {
          url.host = "fedi.soph.zip";
        };

        "Pleroma.Web.WebFinger" = {
          domain = "soph.zip";
        };

        # ":mrf_steal_emoji" = {
        #   hosts = [
        #     "zug.network"
        #   ];
        #   download_unknown_size = true;
        # };
      };
    };
  };
}
