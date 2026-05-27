{ ... }:
{
  networking.hostName = "roboco";
  networking.domain = "dev";

  soph.microvm = {
    enable = true;
    cid = 20;

    nginx = {
      enable = true;
      private = true;
      privateClientId = "77b20d53-938b-4de2-99df-2bd2bd63d751";
      virtualHosts = {
        "qbittorrent.roboco.dev" = {
          locations = {
            "/" = {
              return = "200 'Harooobooooo~'";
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

  virtualisation.podman = {
    enable = true;
  };
}
