{ ... }:
{
  imports = [ ../common.nix ];
  microvm.vsock.cid = 14;

  networking.hostName = "r1n4";
  networking.domain = "eu";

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
