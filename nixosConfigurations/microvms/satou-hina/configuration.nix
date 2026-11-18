{ config, pkgs, ... }:
{
  networking.hostName = "satou-hina";
  networking.domain = "sophiah.gay";

  microvm.mem = 2 * 1024 + 1;

  age.secrets."atticd.env" = {
    file = ../../../secrets/microvm-satou-hina-attic.env.age;
    mode = "600";
    owner = "atticd";
  };

  nixpkgs.overlays = [
    (final: prev: {
      # Overriding client overrides server;
      # see https://github.com/NixOS/nixpkgs/blob/nixos-unstable/pkgs/by-name/at/attic-server/package.nix
      attic-client = prev.attic-client.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          (pkgs.fetchurl {
            url = "https://github.com/zhaofengli/attic/pull/362.patch";
            hash = "sha256-sgNPumZjX8+l7msmyOlNBTKoKG1LhP+cLiYT//nSVyk=";
          })
          (pkgs.fetchurl {
            url = "https://github.com/zhaofengli/attic/pull/311.patch";
            hash = "sha256-2PNRa6LuC0UuK2jnysgUzjLXkfnKpM/nme6N26ZFrVo=";
          })
        ];
      });
    })
  ];

  soph.microvm = {
    enable = true;
    cid = 94;
    varLibStorage = 16 * 1024;

    nginx = {
      enable = true;
      iocaine.enable = false;

      virtualHosts = {
        "${config.networking.fqdn}" = {
          http2 = false;
          locations."/" = {
            iocaine.enable = false;
            proxyPass = "http://[::1]:8080";
            extraConfig = ''
              client_max_body_size 0;
              proxy_read_timeout 1d;
              proxy_send_timeout 1d;
              send_timeout       3600s;
            '';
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
    environmentFile = config.age.secrets."atticd.env".path;

    settings = {
      listen = "[::1]:8080";
      allowed-hosts = [ config.networking.fqdn ];
      api-endpoint = "https://${config.networking.fqdn}/";
      max-nar-info-size = 1024 * 1024;
      soft-delete-caches = false;

      database = {
        url = "postgres://atticd@atticd/atticd?host=/run/postgresql";
        max-connections = 10;
        min-connections = 1;
        acquire-timeout = "1s";
      };

      storage = {
        type = "s3";
        region = "catnest";
        bucket = "satou-hina";
        endpoint = "https://s3.ex-machina.sophiah.gay";
        concurrent-uploads = 2; # Idk how fast it is but lets try being more careful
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

  microvm.shares = [
    {
      # /tmp because PrivateTmp = yes
      source = "/tmp";
      mountPoint = "/tmp";
      tag = "satou-tmp";
      proto = "virtiofs";
    }
  ];
}
