{ self, ... }:
{
  networking.hostName = "sophiah";
  networking.domain = "gay";

  soph.microvm = {
    enable = true;
    cid = 19;

    nginx =
      let
        sophiahGayHost = {
          http2 = false;
          locations = {
            "/xrpc/" = {
              proxyPass = "http://mococo.dev.sophiah.gay:26430";
              proxyWebsockets = true;
              iocaine.enable = false;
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

        inherit virtualHosts;
      };
  };
}
