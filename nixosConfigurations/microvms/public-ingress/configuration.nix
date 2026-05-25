{ self, ... }:
{
  imports = [ ../common-nginx.nix ];

  microvm.vsock.cid = 19;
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
      inherit virtualHosts;
    };
}
