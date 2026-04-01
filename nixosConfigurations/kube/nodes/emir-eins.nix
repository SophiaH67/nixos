{ self, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

  systemd.network.networks."10-lan-bridge".networkConfig.Address = [
    {
      address = "2a02:810d:6f83:ad00:b0c1::2";
      prefixLength = 64;
    }
  ];

  networking.hostName = "emir-eins";
  networking.domain = "ex-machina.sophiah.gay";

  microvm.vms = {
    microvm-rina = {
      flake = self;
      # Specify from where to let `microvm -u` update later on
      updateFlake = "git+file:///etc/nixos";
    };
  };
}
