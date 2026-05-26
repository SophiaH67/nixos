{
  config,
  lib,
  ...
}:
{
  options.soph.microvm.nginx.enable = lib.mkEnableOption "Soph MicroVM Nginx";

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
    };

    networking.firewall.allowedTCPPorts = [
      80
      443
    ];
  };
}
