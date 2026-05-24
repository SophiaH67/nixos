{ self, lib, ... }:
{
  imports = [ ../common.nix ];
  microvm.vsock.cid = 19;
  microvm.vcpu = 4;

  networking.hostName = "sophiah";
  networking.domain = "gay";

  services.nginx =
    let
      sophiahGayHost = {
        enableACME = true;
        forceSSL = true;
        locations = {
          "/xrpc/" = {
            proxyPass = "http://mococo.dev.sophiah.gay:26430";
            proxyWebsockets = true;
            extraConfig = ''
              client_max_body_size 100m;
            '';
          };

          "/.well-known/atproto-did" = {
            return = "200 'did:plc:lupxrpichygfzuvvx2qdjwbq'";
            extraConfig = ''
              add_header Content-Type text/plain;
            '';
          };

          "/" = {
            root = self.packages.x86_64-linux.sophia-banner-html;
            index = "index.html";
            tryFiles = "$uri $uri/ =404";
          };
        };
      };

      virtualHosts = {
        "sophiah.gay" = sophiahGayHost;
        "sophia.sophiah.gay" = sophiahGayHost;
      };
    in
    {
      enable = true;

      recommendedGzipSettings = true;
      recommendedOptimisation = true;
      recommendedProxySettings = true;
      recommendedTlsSettings = true;

      inherit virtualHosts;
    };

  networking.firewall.allowedTCPPorts = [
    80
    443
  ];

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
    description = "Ensure existence of the /persist/acmi dir";
    script = ''
      mkir -p /persist/acme
    '';
    before = [ "var-lib-acme.mount" ];
    after = [ "persist.mount" ];
  };
}
