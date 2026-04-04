{
  imports = [
    ../common.nix
    ./sounds.nix
  ];
  microvm.vsock.cid = 66;
  microvm.mem = 1024;
  microvm.vcpu = 1;

  networking.hostName = "moshimoshi";

  # -=-=- Asterisk -=-=-
  services.asterisk = {
    enable = true;
    confFiles = {
      "extensions.conf" = builtins.readFile ./asterisk/extensions.conf;
      "pjsip.conf" = builtins.readFile ./asterisk/pjsip.conf;
      "logger.conf" = builtins.readFile ./asterisk/logger.conf;
    };
  };

  networking.firewall.allowedUDPPorts = [
    5060
    5061
  ];
  networking.firewall.allowedUDPPortRanges = [
    {
      from = 1024;
      to = 65535;
    }
  ]; # I cannot figure out how to constrain asterisk, so whatever...
}
