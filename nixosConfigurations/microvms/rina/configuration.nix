{ config, ... }:
let
  fedi-host = "f3d1.r1n4.eu";
in
{
  microvm.vcpu = 3;
  microvm.mem = 2049;

  soph.microvm = {
    enable = true;
    cid = 14;

    nginx.enable = true;
  };

  networking.hostName = "r1n4";
  networking.domain = "eu";

  services.caddy = {
    enable = true;
    openFirewall = true;
    email = "r1n4@r1n4.eu";
    dataDir = "/persist/caddy";

    virtualHosts = {
      "r1n4.eu" = {
        http2 = false;
        extraConfig = ''
          redir /.well-known/host-meta* https://${fedi-host}{uri} permanent
          redir /.well-known/webfinger* https://${fedi-host}{uri} permanent
          redir /.well-known/nodeinfo*  https://${fedi-host}{uri} permanent

          root ${./r1n4.eu}
          file_server

          handle_errors {
          	respond "{err.status_code} meows. {err.status_text} :c"
          }
        '';
      };

      ${fedi-host} = {
        http2 = false;
        extraConfig = ''
          encode zstd gzip

          handle_path /metrics { respond 403; }
          handle_path /readyz { respond 403; }
          handle_path /livez { respond 403; }
          reverse_proxy * http://[::1]:${toString config.services.gotosocial.settings.port} {
            flush_interval -1
          }
        '';
        logFormat = "output discard";
      };
    };
  };

  services.gotosocial = {
    enable = true;
    setupPostgresqlDB = true;
    settings = {
      application-name = "R1n4 S0c1@l";
      host = fedi-host;
      account-domain = "r1n4.eu";
      bind-address = "::1";
      storage-backend = "local";
      storage-local-base-path = "/persist/gotosocial/storage";
    };
  };
  systemd.services.gotosocial.unitConfig = {
    RequiresMountsFor = [ config.services.gotosocial.settings.storage-local-base-path ];
    ReadWritePaths = [ config.services.gotosocial.settings.storage-local-base-path ];
  };
  services.postgresql.dataDir = "/persist/postgresql";
}
