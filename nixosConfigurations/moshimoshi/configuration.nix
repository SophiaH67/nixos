{ pkgs, ... }:
{
  imports = [ ./sounds.nix ];

  networking.hostName = "moshimoshi";

  soph.base.enable = true;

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
