{ self, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

  networking.interfaces.br0.ipv6.addresses = [
    {
      address = "2a02:810d:6f87:59b1:b0c1::3";
      prefixLength = 64;
    }
  ];
  networking.interfaces.br0.ipv4.addresses = [
    {
      address = "192.168.178.213";
      prefixLength = 24;
    }
  ];

  networking.hostName = "emir-zwei";
  networking.domain = "ex-machina.sophiah.gay";

  microvm.vms = {
    microvm-moshimoshi = {
      flake = self;
      # Specify from where to let `microvm -u` update later on
      updateFlake = "git+https://xn--55q89qy6p.com/Soph/nixos.git";
    };

    microvm-soph = {
      flake = self;
      updateFlake = "git+https://xn--55q89qy6p.com/Soph/nixos.git";
    };
  };
}
