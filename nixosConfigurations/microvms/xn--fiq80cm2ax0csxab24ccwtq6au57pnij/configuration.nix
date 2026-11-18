{ config, ... }:
{
  soph.microvm = {
    enable = true;
    cid = 8;

    nginx.enable = true;
  };
  microvm.vcpu = 2;
  microvm.mem = 2049;

  networking.hostName = "xn--fiq80cm2ax0csxab24ccwtq6au57pnij";
  networking.domain = "xn--55q89qy6p.com";

  services.caddy = {
    enable = true;
    openFirewall = true;
    email = "admin@xn--55q89qy6p.com";
    dataDir = "/persist/caddy";

    virtualHosts = {
      "xn--fiq80cm2ax0csxab24ccwtq6au57pnij.xn--55q89qy6p.com" = {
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
      application-name = "去中心化公民沟通倡议";
      host = "xn--fiq80cm2ax0csxab24ccwtq6au57pnij.xn--55q89qy6p.com";
      bind-address = "::1";
      storage-backend = "local";
      storage-local-base-path = "/persist/gotosocial/storage";

      oidc-enabled = true;
      oidc-idp-name = "公民身份识别系统";
      oidc-issuer = "https://xn--15qt0w.xn--55q89qy6p.com";
      oidc-client-id = "ddb3e686-1ab6-4eea-a68e-4c71c5f3c548";
      oidc-client-secret = "GoeZTnIK5m8Qx8Waowk8bRpKe4eew8By";
      oidc-allowed-groups = [ "fedi" ];
      oidc-admin-groups = [ "fedi_admin" ];
    };
  };
  systemd.services.gotosocial.unitConfig = {
    RequiresMountsFor = [ config.services.gotosocial.settings.storage-local-base-path ];
    ReadWritePaths = [ config.services.gotosocial.settings.storage-local-base-path ];
  };
  services.postgresql.dataDir = "/persist/postgresql";
}
