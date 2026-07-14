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
        name: (self.nixosConfigurations.${name}.config.sophices.isla.enable or false)
      ) (builtins.attrNames self.nixosConfigurations);
    in
    map (name: {
      hostName = self.nixosConfigurations.${name}.config.networking.hostName;
      configName = name;
    }) islaEnabled;
  filteredPeers = builtins.filter (h: h.hostName != config.networking.hostName) peers;
  peersHostnames = map (h: h.hostName) peers;
in
{
  options.sophices.isla.enable = lib.mkOption {
    type = lib.types.bool;
    default = builtins.pathExists ../../../secrets/isla-${config.networking.hostName}-wgpriv.age;
    description = "Enable Isla. Defaults to yes if a private key was found for this host";
  };
  options.sophices.isla.ip = lib.mkOption {
    type = lib.types.str;
    default = (mkIp config.networking.hostName);
  };

  config = lib.mkIf config.sophices.isla.enable {
    age.secrets."isla-${config.networking.hostName}-wgpriv" = {
      file = ../../../secrets/isla-${config.networking.hostName}-wgpriv.age;
    };

    networking.search = [ "isla" ];
    networking.nameservers = lib.mkIf config.soph.base.enable (
      lib.mkOrder 2000 (map mkIp peersHostnames)
    );

    networking.firewall.allowedUDPPorts = [ config.networking.wireguard.interfaces.isla0.listenPort ];
    networking.firewall.interfaces.isla0 = {
      allowedTCPPorts = [
        config.services.prometheus.exporters.node.port
      ]
      ++ config.services.openssh.ports
      ++ lib.optional config.services.unbound.enable 53;
      allowedUDPPorts = [ ] ++ lib.optional config.services.unbound.enable 53;
    };
    services.fail2ban.ignoreIP = map mkIp peersHostnames;

    boot.extraModulePackages = [ config.boot.kernelPackages.amneziawg ];

    networking.wireguard = {
      enable = true;
      useNetworkd = false;
      interfaces.isla0 = {
        listenPort = 51110; # aira
        mtu = 1280;
        dynamicEndpointRefreshSeconds = 300;
        ips = [
          "${(config.sophices.isla.ip)}/128"
        ];
        privateKeyFile = config.age.secrets."isla-${config.networking.hostName}-wgpriv".path;
        type = "amneziawg";
        extraOptions = {
          Jc = 3;
          Jmin = 50;
          Jmax = 1000;
          S1 = 19;
          S2 = 37;
          S3 = 29;
          S4 = 15;
          H1 = 3898119055;
          H2 = 2383596633;
          H3 = 1364358862;
          H4 = 3373861210;
        };
        peers = map (peer: {
          name = peer.hostName;
          allowedIPs = [
            "${(mkIp peer.hostName)}/128"
          ];
          publicKey = builtins.readFile ../../../secrets/isla-${peer.hostName}-wgpub;

          endpoint =
            let
              domainConfig = self.nixosConfigurations.${peer.configName}.config.networking.domain or null;
              domain = if domainConfig == null then "dev.sophiah.gay" else domainConfig;
            in
            "${peer.hostName}.${domain}:${toString config.networking.wireguard.interfaces.isla0.listenPort}";

          persistentKeepalive = lib.mkIf (peer.hostName == "stats") (67 / 2);
        }) filteredPeers;
      };
    };

    services.unbound.settings = {
      local-zone = ''"isla." static'';
      local-data = map (peer: ''"${peer}.isla. AAAA ${mkIp peer}"'') peersHostnames;
      server = {
        interface = [ config.sophices.isla.ip ];
        access-control = map (peer: "${mkIp peer}/128 allow") peersHostnames;
      };
    };

    networking.extraHosts = lib.strings.concatStringsSep "\n" (
      map (peer: "${mkIp peer} ${peer}.isla") peersHostnames
    );

    services.prometheus.exporters.node = {
      enable = true;
      port = 51116;
      enabledCollectors = [
        "systemd"
      ];
    };

    nixpkgs.overlays = [
      (kfinal: kprev: {
        linuxPackages_latest = kprev.linuxPackages_latest.extend (
          lpfinal: lpprev: {
            amneziawg = kprev.linuxPackages_latest.amneziawg.overrideAttrs (old: {
              patches = (old.patches or [ ]) ++ [
                (kprev.pkgs.fetchpatch2 {
                  name = "tmp-fix-for-new-kernel-without-ipv6-stub.patch";
                  url = "https://github.com/amnezia-vpn/amneziawg-linux-kernel-module/commit/2a764691e22f15770aa1551ecae12c0431dbd651.patch?full_index=1";
                  stripLen = 1;
                  hash = "sha256-0BcCDBu5XHk1kTrx/24Nwq15n01tCRqnQfBkEvzJmxs=";
                })
              ];
            });
          }
        );
      })
    ];
  };
}
