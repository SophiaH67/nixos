{
  config,
  lib,
  ...
}:
let
  mkIpPart = str: builtins.substring 0 4 (builtins.hashString "sha1" str);
  mkIp = str: "2a02:810d:6f87:5951::${mkIpPart str}";
in
{
  options.sophices.yuri.enable = lib.mkOption {
    type = lib.types.bool;
    default = builtins.pathExists ../../../secrets/yuri-${config.networking.hostName}-wgpriv.age;
    description = "Enable Yuri. Defaults to yes if a private key was found for this host";
  };
  options.sophices.yuri.ip = lib.mkOption {
    type = lib.types.str;
    default = (mkIp config.networking.hostName);
  };

  config = lib.mkIf config.sophices.yuri.enable {
    age.secrets."yuri-${config.networking.hostName}-wgpriv" = {
      file = ../../../secrets/yuri-${config.networking.hostName}-wgpriv.age;
    };

    networking.firewall.allowedUDPPorts = [ config.networking.wireguard.interfaces.yuri0.listenPort ];

    networking.wireguard = {
      enable = true;
      useNetworkd = false;
      interfaces.yuri0 = {
        listenPort = 28843;
        mtu = 1280;
        dynamicEndpointRefreshSeconds = 300;
        ips = [
          "${(config.sophices.yuri.ip)}/128"
        ];
        privateKeyFile = config.age.secrets."yuri-${config.networking.hostName}-wgpriv".path;
        type = "wireguard";
        peers = [
          {
            name = "mikrotik";
            allowedIPs = [
              "2a02:810d:6f87:5900::/56"
            ];
            publicKey = "jxJ8uli+GVAUaAWzqBxqiKWdIqXiRni3FpHe94pKm30=";
            endpoint = "146.52.226.229:28843";
          }
        ];
      };
    };
  };
}
