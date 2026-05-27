{
  config,
  lib,
  ...
}:
{
  options.soph.microvm.nginx.enable = lib.mkEnableOption "Soph MicroVM Nginx";
  options.soph.microvm.nginx.virtualHosts = lib.mkOption {
    description = "virtualHosts to wrap and add";
    default = { };
  };
  options.soph.microvm.nginx.private = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Only allow connections from private ips";
  };
  options.soph.microvm.nginx.privateClientId = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    description = "Only allow connections from private ips";
  };

  config = lib.mkIf config.soph.microvm.nginx.enable {
    security.acme = {
      acceptTerms = true;
      defaults.email = "acme@sophiah.gay";
    };

    fileSystems."/var/lib/acme" = {
      depends = [
        "/persist"
      ];
      device = "/persist/acme";
      fsType = "none";
      options = [
        "bind"
      ];
    };

    systemd.services.ensureAcmeDir = {
      description = "Ensure existence of the acme dir";
      script = ''
        mkir -p /persist/acme
      '';
      before = [ "var-lib-acme.mount" ];
      after = [ "persist.mount" ];
    };

    age.secrets = lib.mkIf (config.soph.microvm.nginx.privateClientId != null) {
      "microvm-${config.soph.microvm.nginx.privateClientId}-oauth2keyfile" = {
        file = ../../secrets/microvm-${config.soph.microvm.nginx.privateClientId}-oauth2keyfile.age;
      };

      "microvm-${config.soph.microvm.nginx.privateClientId}-cookiesecret" = {
        file = ../../secrets/microvm-${config.soph.microvm.nginx.privateClientId}-cookiesecret.age;
      };
    };

    services.oauth2-proxy = lib.mkIf (config.soph.microvm.nginx.privateClientId != null) {
      enable = true;
      reverseProxy = true;
      provider = "oidc";
      loginURL = "https://xn--15qt0w.xn--55q89qy6p.com/authorize";
      clientID = config.soph.microvm.nginx.privateClientId;
      clientSecretFile =
        config.age.secrets."microvm-${config.soph.microvm.nginx.privateClientId}-oauth2keyfile".path;
      oidcIssuerUrl = "https://xn--15qt0w.xn--55q89qy6p.com";
      email.domains = [ "*" ];
      cookie.expire = "1h";
      cookie.secretFile =
        config.age.secrets."microvm-${config.soph.microvm.nginx.privateClientId}-cookiesecret".path;
    };

    services.nginx = {
      enable = true;

      recommendedGzipSettings = true;
      recommendedOptimisation = true;
      recommendedProxySettings = true;
      recommendedTlsSettings = true;

      commonHttpConfig = ''
        allow 2a02:810d:6f87:5964::/64;
        deny all;
      '';

      virtualHosts = lib.mapAttrs (
        name: vhostConfig:
        (lib.attrsets.recursiveUpdate
          (lib.attrsets.recursiveUpdate {
            enableACME = true;
            forceSSL = true;
          } vhostConfig)
          {
            locations = lib.mapAttrs (
              nameName: locationConfig:
              (lib.attrsets.recursiveUpdate locationConfig {
                prependConfig = lib.mkIf config.soph.microvm.nginx.private ''
                  allow 2a02:810d:6f87:5964::/64;
                  deny all;
                '';
              })
            ) vhostConfig.locations;
          }
        )
      ) config.soph.microvm.nginx.virtualHosts;
    };

    networking.firewall.allowedTCPPorts = [
      80
      443
    ];
  };
}
