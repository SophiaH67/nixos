{ pkgs, ... }:
{
  networking.hostName = "sni-sna-snid";

  microvm.mem = 256;

  soph.microvm = {
    enable = true;
    cid = 92;
    storage = 256;
  };

  networking.firewall.allowedTCPPorts = [ 443 ];

  systemd.services.snid = {
    description = "4->6 tls proxy";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];
    requires = [ "network-online.target" ];
    path = with pkgs; [ snid ];
    script = "snid -listen tcp:0.0.0.0:443 -mode tcp -backend-cidr 2a02:810d:7824:8f00::/56";
    serviceConfig = {
      DynamicUser = true;
      AmbientCapabilities = [ "CAP_NET_BIND_SERVICE" ];
      Restart = "always";
      RestartSec = 5;
    };
  };
}
