{ self, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

  networking.hostName = "emir-eins";
  networking.domain = "ex-machina.sophiah.gay";

  systemd.network.networks."70-android-usb" = {
    matchConfig.Name = "enp0s20f0u2";
    networkConfig.DHCP = "yes";
  };

  networking.nat = {
    enable = true;
    enableIPv6 = true;

    internalInterfaces = [ "br0" ];
    externalInterface = "enp0s20f0u2";
    forwardPorts = [
      {
        sourcePort = "80";
        proto = "tcp";
        destination = "10.51.128.1:80";
      }
      {
        sourcePort = "443";
        proto = "tcp";
        destination = "10.51.128.1:443";
      }
    ];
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
