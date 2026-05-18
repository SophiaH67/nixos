{ ... }:
{
  imports = [ ../common.nix ];
  microvm.vsock.cid = 19;
  microvm.mem = 1025;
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
            proxyPass = "http://192.168.178.89:26430";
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
            proxyPass = "http://192.168.178.89:26431";
          };
        };
      };

      virtualHosts = {
        "sophiah.gay" = sophiahGayHost;
        "sophia67ahopf3y5mwb6772pcbyy237fbwmj3tqbbcwkhdnm2ttb42yd.onion" = sophiahGayHost // {
          enableACME = false;
        };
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
}
