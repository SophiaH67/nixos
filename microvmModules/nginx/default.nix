{
  config,
  lib,
  ...
}:
{
  options.soph.microvm.nginx.enable = lib.mkEnableOption "Soph MicroVM Nginx";
  options.soph.microvm.nginx.virtualHosts = lib.mkOption {
    description = "virtualHosts to wrap and add";
  };
  options.soph.microvm.nginx.private = lib.mkOption {
    type = lib.types.bool;
    default = false;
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

    services.nginx = {
      enable = true;

      recommendedGzipSettings = true;
      recommendedOptimisation = true;
      recommendedProxySettings = true;
      recommendedTlsSettings = true;

      virtualHosts = lib.mapAttrs (
        name: vhostConfig:
        {
          enableACME = true;
          forceSSL = true;
        }
        // (
          if config.soph.microvm.nginx.private then
            {
              extraConfig = lib.mkBefore ''
                allow 2a02:810d:6f87:5900::/56;
                deny all;
              '';
            }
          else
            { }
        )
        // vhostConfig
      ) config.soph.microvm.nginx.virtualHosts;
    };

    networking.firewall.allowedTCPPorts = [
      80
      443
    ];
  };
}
