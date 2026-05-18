{ self, inputs, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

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

    microvm-public-ingress = {
      config = {
        imports = [
          inputs.microvm.nixosModules.microvm
          ../../microvms/public-ingress/configuration.nix
        ];
      };
    };
  };
}
