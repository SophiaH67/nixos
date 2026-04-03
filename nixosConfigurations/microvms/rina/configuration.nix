{ config, ... }:
{
  imports = [ ../common.nix ];
  microvm.vsock.cid = 14;

  networking.hostName = "r1n4";
  networking.domain = "eu";

  systemd.services.caddy-fixer = {
    enable = true;
    serviceConfig = {
      ExecStart = ''
        mkdir -p ${config.services.caddy.dataDir}
        chown ${config.services.caddy.user}:${config.services.caddy.group} "${config.services.caddy.dataDir}"
      '';
    };
    wantedBy = [ "caddy.service" ];
  };

  services.caddy = {
    enable = true;
    openFirewall = true;
    email = "r1n4@r1n4.eu";
    dataDir = "/persist/caddy";

    virtualHosts = {
      "r1n4.eu" = {
        extraConfig = ''
          respond "Meow"
        '';
      };
    };
  };
}
