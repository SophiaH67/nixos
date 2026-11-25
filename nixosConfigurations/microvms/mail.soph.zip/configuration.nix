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

  security.acme.certs."mail.soph.zip".reloadServices = [ "aerogramme.service" ];
  systemd.services."aerogramme" = {
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    requires = [ "network-online.target" ];
    serviceConfig = {
      ExecStart =
        let
          certsDir = config.security.acme.certs."mail.soph.zip".directory;
        in
        "${lib.getExe pkgs.aerogramme} -c ${
          toString (
            pkgs.writers.writeTOML "aerogramme.toml" {
              role = "Provider";
              pid = "/tmp/aerogramme.pid";

              auth.bind_addr = "[::1]:12345";
              imap = {
                bind_addr = "[::]:993";
                certs = "${certsDir}/cert.pem";
                key = "${certsDir}/key.pem";
              };

              dav = {
                bind_addr = "[::]:8087";
                certs = "${certsDir}/cert.pem";
                key = "${certsDir}/key.pem";
              };

              users = {
                user_driver = "Static";
                user_list = "/var/lib/aerogramme/users.toml";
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
