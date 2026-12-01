{
  config,
  pkgs,
  ...
}:
{
  networking.hostName = "i";
  networking.domain = "sophiah.gay";
  networking.hosts = {
    "10.51.128.5" = [ "xn--15qt0w.xn--55q89qy6p.com" ];
  };

  microvm.mem = 6 * 1024;
  microvm.vcpu = 4;

  soph.microvm = {
    enable = true;
    cid = 12;
    storage = 1024;
    varLibStorage = 4096;

    nginx = {
      enable = true;
      private = false;
      virtualHosts = {
        "i.sophiah.gay" = {
          locations = {
            "/" = {
              proxyWebsockets = true;
              iocaine.enable = false;
              proxyPass = "http://[::1]:${toString config.services.immich.port}";
              # idk if g also works but this should definitely work
              extraConfig = ''
                client_max_body_size 50000m;
                proxy_read_timeout 1d;
                proxy_send_timeout 1d;
                send_timeout       600s;
                proxy_request_buffering off;
                client_body_buffer_size 1024k;
              '';
            };
          };
        };
      };
    };
  };

  services.immich = {
    enable = true;
    database = {
      enable = true;
      createDB = false;
      name = "immich";
      user = "postgres";
      # When listening on unix, postgres instead uses OS username
      # Since it was docker before with tcp this is easier
      host = "127.0.0.1";
    };
    # Todo; yeaaaah
    secretsFile = toString (
      pkgs.writeText "immich-secrets" ''
        DB_PASSWORD=postgres
        IMMICH_MEDIA_LOCATION=/data
      ''
    );
  };

  # to match docker container id
  users.users.immich.uid = 1042;
  users.groups.immich.gid = 1042;

  services.postgresql.package = pkgs.postgresql_14;

  microvm.shares = [
    {
      source = "/Fuwawa/photos";
      mountPoint = "/data";
      readOnly = false;
      tag = "photos";
      proto = "virtiofs";
    }
    # Verified with a vm, should be the right path!
    {
      source = "/Fuwawa/appdata/immich/db";
      mountPoint = "/var/lib/postgresql/14";
      readOnly = false;
      tag = "appdata-immich-db";
      proto = "virtiofs";
    }
  ];
}
