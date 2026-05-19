{
  config,
  lib,
  self,
  ...
}:
let
  mkIpPart = str: builtins.substring 0 4 (builtins.hashString "sha1" str);
  mkIp = str: "fd31:a15a::${mkIpPart str}";
  peers =
    let
      islaEnabled = builtins.filter (
        name: self.nixosConfigurations.${name}.config.sophices.isla.enable or false
      ) (builtins.attrNames self.nixosConfigurations);
    in
    map (name: self.nixosConfigurations.${name}.config.networking.hostName) islaEnabled;
  filteredPeers = builtins.filter (h: h != config.networking.hostName) peers;
in
{
  options.sophices.isla.enable = lib.mkOption {
    type = lib.types.bool;
    default = builtins.pathExists ../../../secrets/isla-${config.networking.hostName}-wgpriv.age;
    description = "Enable Isla. Defaults to yes if a private key was found for this host";
  };

  config = lib.mkIf config.sophices.isla.enable {
    age.secrets."isla-${config.networking.hostName}-wgpriv" = {
      file = ../../../secrets/isla-${config.networking.hostName}-wgpriv.age;
      mode = "444";
    };

    networking.search = [ "isla" ];
    networking.nameservers = lib.mkOrder 2000 (map mkIp peers);

    networking.firewall.allowedUDPPorts = [
      config.networking.wireguard.interfaces.isla0.listenPort
      config.networking.wireguard.interfaces.isla1.listenPort
    ];
    networking.firewall.interfaces = rec {
      isla0 = {
        allowedTCPPorts =
          [ ]
          ++ config.services.openssh.ports
          ++ lib.optional config.services.prometheus.exporters.node.enable config.services.prometheus.exporters.node.port
          ++ lib.optional config.services.unbound.enable 53;
        allowedUDPPorts = [ ] ++ lib.optional config.services.unbound.enable 53;
      };
      isla1 = isla0;
    };
    services.fail2ban.ignoreIP = map mkIp peers;

    boot.extraModulePackages = [ config.boot.kernelPackages.amneziawg ];

    networking.wireguard = {
      enable = true;
      interfaces = rec {
        isla0 = {
          listenPort = 51110; # aira
          mtu = 1280;
          metric = 700;
          dynamicEndpointRefreshSeconds = 300;
          ips = [
            "${(mkIp config.networking.hostName)}/128"
          ];
          privateKeyFile = config.age.secrets."isla-${config.networking.hostName}-wgpriv".path;
          peers = map (peer: {
            name = peer;
            allowedIPs = [
              "${(mkIp peer)}/128"
            ];
            publicKey = builtins.readFile ../../../secrets/isla-${peer}-wgpub;

            endpoint =
              let
                domainConfig = self.nixosConfigurations.${peer}.config.networking.domain or null;
                domain = if domainConfig == null then "dev.sophiah.gay" else domainConfig;
              in
              "${peer}.${domain}:${toString config.networking.wireguard.interfaces.isla0.listenPort}";
          }) filteredPeers;
        };

        isla1 = isla0 // {
          listenPort = isla0.listenPort + 1;
          metric = isla0.metric + 1;
          type = "amneziawg";
          peers = map (
            peer:
            peer
            // {
              endpoint = builtins.substring 0 ((builtins.stringLength peer.endpoint) - 1) peer.endpoint + "1";
            }
          ) isla0.peers;
        };
      };
    };

    services.unbound.settings = {
      local-zone = ''"isla." static'';
      local-data = map (peer: ''"${peer}.isla. AAAA ${mkIp peer}"'') peers;
      server = {
        interface = [ (mkIp config.networking.hostName) ];
        access-control = map (peer: "${mkIp peer}/128 allow") peers;
      };
    };

    users.groups.isla-sshable = { };

    services.openssh.settings.AllowGroups = [ "isla-sshable" ];
  };
}
