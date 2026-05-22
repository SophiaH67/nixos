{ self, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

  networking.hostName = "emir-zwei";
  networking.domain = "ex-machina.sophiah.gay";

  microvm.vms = {
    microvm-moshimoshi = {
      evaluatedConfig = self.nixosConfigurations.microvm-moshimoshi;
    };

    microvm-soph = {
      evaluatedConfig = self.nixosConfigurations.microvm-soph;
    };

    microvm-public-ingress = {
      evaluatedConfig = self.nixosConfigurations.microvm-public-ingress;
    };
  };
}
