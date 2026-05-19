{ inputs, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

  networking.hostName = "emir-zwei";
  networking.domain = "ex-machina.sophiah.gay";

  microvm.vms = {
    microvm-moshimoshi = {
      config = {
        imports = [
          inputs.microvm.nixosModules.microvm
          ../../microvms/moshimoshi/configuration.nix
        ];
      };
    };

    microvm-soph = {
      config = {
        imports = [
          inputs.microvm.nixosModules.microvm
          ../../microvms/soph/configuration.nix
        ];
      };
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
