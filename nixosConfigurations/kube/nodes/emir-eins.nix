{ self, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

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
