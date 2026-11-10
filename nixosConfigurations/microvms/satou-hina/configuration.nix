{ config, ... }:
{
  networking.hostName = "satou-hina";
  networking.domain = "sophiah.gay";

  soph.microvm = {
    enable = true;
    cid = 94;
    varLibStorage = 16 * 1024;

    nginx = {
      enable = true;

      virtualHosts = {
        "${config.networking.fqdn}" = {
          locations."/" = {
            return = "200 Meow";
          };
        };
      };
    };
  };

  services.postgresql = {
    enable = true;
    ensureUsers = [
      {
        name = "atticd";
        ensureDBOwnership = true;
      }
    ];
    ensureDatabases = [ "atticd" ];
  };

  services.atticd = {
    enable = true;

    # Replace with absolute path to your environment file
    environmentFile = "/var/lib/secrets/atticd.env";

    settings = {
      listen = "[::1]:8080";
      allowed-hosts = [ config.networking.fqdn ];
      api-endpoint = "https://${config.networking.fqdn}/";
      max-nar-info-size = 1024 * 1024;
      soft-delete-caches = false;

      database = {
        url = "postgres://atticd@atticd/atticd?host=/run/postgresql";
      };

      storage = {
        type = "s3";
        region = "catnest";
        bucket = "satou-hina";
        endpoint = "https://s3.ex-machina.sophiah.gay";
      };

      jwt = { };

      chunking = {
        nar-size-threshold = 64 * 1024;
        min-size = 16 * 1024;
        avg-size = 5 * 1024 * 1024;
        max-size = 10 * 1024 * 1024;
      };

      compression.type = "none"; # garage/s3 already does compression

      garbage-collection = {
        interval = "12 hours";
        default-retention-period = "3 months";
      };
    };
  };
}
