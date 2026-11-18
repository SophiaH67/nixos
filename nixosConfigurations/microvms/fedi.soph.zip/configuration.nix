{
  self,
  pkgs,
  config,
  ...
}:
let
  stealFromPleroma = (
    packName:
    pkgs.stdenvNoCC.mkDerivation {
      name = "pleroma-stickerpack-${packName}";

      src = pkgs.fetchgit {
        url = "https://git.envs.net/envs/pleroma-custom.git";
        rev = "3169b2344aaea5ef9a770246772f43a9ffdf32ea";
        hash = "sha256-i83TnSanlaHzglpf3JTVIG7SGHzy/dMGGN+EI7T0snA=";
      };

      installPhase = "mkdir -p $out && cp -r $src/static/emoji/${packName}/* $out/";
    }
  );
in
{
  soph.microvm = {
    enable = true;
    cid = 28;

    varLibStorage = 32 * 1024; # for media and stuff as well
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
            http2 = false;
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
            http2 = false;
            locations = {
              "/proxy/" = akkomaLocationConfig;
            };
          };
        };
    };
  };

  services.nginx.clientMaxBodySize = "200m";

  microvm.vcpu = 4;
  microvm.mem = 4096;

  networking.hostName = "fedi";
  networking.domain = "soph.zip";

  services.postgresql = {
    enable = true;
  };

  services.libretranslate = {
    enable = true;
    disableWebUI = true;
  };

  services.akkoma = {
    enable = true;
    extraStatic = {
      "emoji/blobs.gg" = pkgs.blobs_gg;
      "emoji/celeste_hearts" = stealFromPleroma "celeste_hearts";
      "emoji/logos" = stealFromPleroma "logos";
      "emoji/neofox" = stealFromPleroma "neofox";
      "emoji/neofox_extra" = stealFromPleroma "neofox_extra";
      "emoji/neocat" = pkgs.fetchzip {
        url = "https://strapi.volpeon.ink/uploads/neocat_5359f48261.zip";
        hash = "sha256-+oGg5H1o7MOLrZv0efpiW65OKH9veHM7EHsTmtPMrNQ=";
        stripRoot = false;
      };

      "static/themes/electric-poles.json" = builtins.fetchurl {
        url = "https://plthemes.vulpes.one/themes/electric-poles/electric-poles.json";
        sha256 = "sha256-5CQk6tlTVbl2gRwh8Sq0daIscKcBTKGbfTIPtpmDyAY=";
      };
      "static/styles.json" = pkgs.stdenvNoCC.mkDerivation {
        name = "styles.json";

        src = pkgs.akkoma-fe;

        dontUnpack = true;

        installPhase = ''
          cat $src/static/styles.json | head -5 > $out
          echo "\"electric-poles\": \"/static/themes/electric-poles.json\"," >> $out
          cat $src/static/styles.json | tail -n +6 >> $out
        '';
      };
    };
    config = {
      ":pleroma" = {
        ":instance" = {
          name = "Soph's Akkoma";
          description = "More detailed description goes... wait.. oh! Hi! Good morning!";
          email = "admin@soph.zip";
          registration_open = false;
          account_approval_required = true;
          export_prometheus_metrics = true;
          max_pinned_statuses = 50;
        };

        ":mrf".policies = map ((pkgs.formats.elixirConf { }).lib.mkRaw) [
          "Pleroma.Web.ActivityPub.MRF.SimplePolicy"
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

        ":frontend_configurations"."frontend_configurations".pleroma_fe.theme = "electric-poles";

        ":translator" = {
          enabled = true;
          module = (pkgs.formats.elixirConf { }).lib.mkRaw "Pleroma.Akkoma.Translators.LibreTranslate";
        };
        ":libre_translate" = {
          url = "http://127.0.0.1:${toString config.services.libretranslate.port}";
        };
      };
    };
  };
}
