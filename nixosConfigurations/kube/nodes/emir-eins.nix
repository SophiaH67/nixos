{ inputs, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

  networking.hostName = "emir-eins";
  networking.domain = "ex-machina.sophiah.gay";

  microvm.vms = {
    microvm-rina = {
      config = {
        imports = [
          inputs.microvm.nixosModules.microvm
          ../../microvms/rina/configuration.nix
        ];
      };
    };

    microvm-xn--fiq80cm2ax0csxab24ccwtq6au57pnij = {
      config = {
        imports = [
          inputs.microvm.nixosModules.microvm
          ../../microvms/xn--fiq80cm2ax0csxab24ccwtq6au57pnij/configuration.nix
        ];
      };
    };
  };
}
