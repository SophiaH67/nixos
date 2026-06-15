{
  self,
  pkgs,
  config,
  ...
}:
{
  soph.microvm = {
    enable = true;
    cid = 28;

    varlibStorage = 32 * 1024; # for media and stuff as well
    nginx = {
      enable = true;
      iocaine.enable = false; # websockets
      virtualHosts =
        let
          akkomaLocationConfig = {
            proxyWebsockets = true;
            recommendedProxySettings = true;
            proxyPass = "http://unix:${
              config.services.akkoma.config.":pleroma"."Pleroma.Web.Endpoint".http.ip
            }";
          };
        in
        {
          "fedi.soph.zip" = {
            locations = {
              "/" = akkomaLocationConfig;
              "/api/v1/akkoma/metrics" = akkomaLocationConfig // {
                extraConfig = ''
                  allow ${self.nixosConfigurations.microvm-stats-soph-zip.config.soph.microvm.ip};
                  deny all;
                '';
              };
            };
          };

          "media.soph.zip" = {
            locations = {
              "/proxy/" = akkomaLocationConfig;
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
          export_prometheus_metrics = true;
        };

        ":mrf".policies = map ((pkgs.formats.elixirConf { }).lib.mkRaw) [
          "Pleroma.Web.ActivityPub.MRF.SimplePolicy"
          "Pleroma.Web.ActivityPub.MRF.StealEmojiPolicy"
        ];

        "Pleroma.Web.Endpoint" = {
          url.host = "fedi.soph.zip";
        };

        "Pleroma.Web.WebFinger" = {
          domain = "soph.zip";
        };

        "Pleroma.Upload".base_url = "https://fedi.soph.zip/media/";

        ":media_preview_proxy" = {
          enabled = true;
          thumbnail_max_width = 1920;
          thumbnail_max_height = 1080;
        };

        ":media_proxy" = {
          enabled = true;
          base_url = "https://media.soph.zip";
        };

        ":mrf_steal_emoji" = {
          hosts = [
            "zug.network"
            "social.asbestos.restaurant"
            "fedi.mldchan.dev"
            "meow.catgirl.dog"
          ];
          download_unknown_size = true;
          size_limit = 100000;
        };
      };
    };
  };
}
