{ self, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

  networking.hostName = "emir-eins";
  networking.domain = "ex-machina.sophiah.gay";

  systemd.network.networks."70-wifi" = {
    matchConfig.Name = "wlan0";
    networkConfig.DHCP = "yes";
    dhcpV4Config = {
      UseDNS = false;
      UseRoutes = true;
      UseGateway = true;
      RouteMetric = 1000;
    };
    dhcpV6Config = {
      UseDNS = false;
    };
    ipv6AcceptRAConfig = {
      UseDNS = false;
      UseGateway = true;
      RouteMetric = 1000;
    };
    linkConfig.RequiredForOnline = "no";
  };

  systemd.network.networks."40-br0-dhcp" = {
    routes = [
      {
        Gateway = "10.51.128.1";
        GatewayOnLink = "yes";
        Destination = "10.51.0.0/16";
        Metric = 500;
      }
      {
        Gateway = "fe80::6f4:1cff:febd:55bb";
        GatewayOnLink = "yes";
        Destination = "2a02:810d:6f87:5900::/56";
        Metric = 500;
      }
    ];
  };

  networking.wireless.iwd.enable = true;
  networking.wireless.iwd.settings = {
    Network = {
      EnableIPv6 = false;
    };
    Settings = {
      AutoConnect = true;
    };
    General.EnableNetworkConfiguration = false;
  };
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
    "net.ipv6.conf.default.forwarding" = 1;
  };

  networking.nftables = {
    enable = true;
    tables."router-nat" = {
      family = "ip";
      content = ''
        chain postrouting {
          type nat hook postrouting priority 100;

          oifname wlan0 masquerade
        }
      '';
    };
  };

  microvm.vms = {
    microvm-rina = {
      evaluatedConfig = self.nixosConfigurations.microvm-rina;
      restartIfChanged = true;
    };

    microvm-xn--fiq80cm2ax0csxab24ccwtq6au57pnij = {
      evaluatedConfig = self.nixosConfigurations.microvm-xn--fiq80cm2ax0csxab24ccwtq6au57pnij;
      restartIfChanged = true;
    };

    microvm-fedi-soph-zip = {
      evaluatedConfig = self.nixosConfigurations.microvm-fedi-soph-zip;
      restartIfChanged = true;
    };
  };
}
