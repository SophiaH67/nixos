{
  config,
  lib,
  pkgs,
  ...
}:
{
  networking.hostName = "mail";
  networking.domain = "soph.zip";

  soph.microvm = {
    enable = true;
    cid = 22;
    storage = 1024;
    varLibStorage = 4096;
    nginx = {
      enable = true;
      virtualHosts.${config.networking.fqdn}.locations."/".return = "200 Meow";
    };
  };

  age.secrets = {
    "users.toml".file = ../../../secrets/mail-soph-zip-users.toml.age;
  };

  networking.firewall.interfaces.isla0 = {
    allowedTCPPorts = [
      993
    ];
  };

  security.acme.certs."mail.soph.zip".reloadServices = [ "aerogramme.service" ];
  systemd.services."aerogramme" = {
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    requires = [ "network-online.target" ];
    serviceConfig = {
      AmbientCapabilities = "CAP_NET_BIND_SERVICE";
      CapabilityBoundingSet = "CAP_NET_BIND_SERVICE";
      Environment = [
        "RUST_LOG=trace"
        "RUST_BACKTRACE=1"
      ];
      LoadCredential =
        let
          certsDir = config.security.acme.certs."mail.soph.zip".directory;
        in
        [
          "users.toml:${config.age.secrets."users.toml".path}"
          "cert.pem:${certsDir}/cert.pem"
          "key.pem:${certsDir}/key.pem"
        ];
      ExecStart =
        let
          secretDir = "/run/credentials/aerogramme.service";
        in

        "${lib.getExe (pkgs.aerogramme)} -c ${
          toString (
            pkgs.writers.writeTOML "aerogramme.toml" {
              role = "Provider";
              pid = "/tmp/aerogramme.pid";

              auth.bind_addr = "[::1]:12345";
              imap = {
                bind_addr = "[::]:993";
                certs = "${secretDir}/cert.pem";
                key = "${secretDir}/key.pem";
              };

              dav = {
                bind_addr = "[::]:8087";
                certs = "${secretDir}/cert.pem";
                key = "${secretDir}/key.pem";
              };

              users = {
                user_driver = "Static";
                user_list = "/run/credentials/aerogramme.service/users.toml";
              };
            }
          )
        } provider daemon";
      StateDirectory = "aerogramme";
      DynamicUser = true;
      PrivateHome = true;
      PrivateTmp = true;
      ProtectHome = true;
      NoNewPrivileges = true;
    };
  };
}
