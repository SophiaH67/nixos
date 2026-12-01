{ self, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

  networking.hostName = "emir-eins";
  networking.domain = "sophiah.gay";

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

    microvm-mail-soph-zip = {
      evaluatedConfig = self.nixosConfigurations.microvm-mail-soph-zip;
      restartIfChanged = true;
    };

    microvm-moshimoshi = {
      evaluatedConfig = self.nixosConfigurations.microvm-moshimoshi;
      restartIfChanged = true;
    };

    microvm-soph = {
      evaluatedConfig = self.nixosConfigurations.microvm-soph;
      restartIfChanged = true;
    };

    microvm-public-ingress = {
      evaluatedConfig = self.nixosConfigurations.microvm-public-ingress;
      restartIfChanged = true;
    };

    microvm-satou-hina = {
      evaluatedConfig = self.nixosConfigurations.microvm-satou-hina;
      restartIfChanged = true;
    };

    microvm-sni-sna-snid = {
      evaluatedConfig = self.nixosConfigurations.microvm-sni-sna-snid;
      restartIfChanged = true;
    };
  };
}
