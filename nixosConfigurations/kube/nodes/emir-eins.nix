{ self, pkgs, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

  networking.interfaces.br0.ipv6.addresses = [
    {
      address = "2a02:810d:6f83:ad00:b0c1::2";
      prefixLength = 64;
    }
  ];
  networking.interfaces.br0.ipv4.addresses = [
    {
      address = "192.168.178.212";
      prefixLength = 24;
    }
  ];

  networking.hostName = "emir-eins";
  networking.domain = "ex-machina.sophiah.gay";

  microvm.vms = {
    microvm-rina = {
      flake = self;
      # Specify from where to let `microvm -u` update later on
      updateFlake = "git+https://xn--55q89qy6p.com/Soph/nixos.git";
    };

    microvm-xn--fiq80cm2ax0csxab24ccwtq6au57pnij = {
      flake = self;
      # Specify from where to let `microvm -u` update later on
      updateFlake = "git+https://xn--55q89qy6p.com/Soph/nixos.git";
    };
  };
}
