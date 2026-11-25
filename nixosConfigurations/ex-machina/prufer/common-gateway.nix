{
  config,
  pkgs,
  lib,
  ...
}:
{
  age.secrets = {
    s3Fullchain = {
      file = ../../../secrets/ex-machina-s3-fullchain.pem.age;
      owner = "nginx";
    };
    s3Privkey = {
      file = ../../../secrets/ex-machina-s3-privkey.pem.age;
      owner = "nginx";
    };
    k2vFullchain = {
      file = ../../../secrets/ex-machina-k2v-fullchain.pem.age;
      owner = "nginx";
    };
    k2vPrivkey = {
      file = ../../../secrets/ex-machina-k2v-privkey.pem.age;
      owner = "nginx";
    };
  };

  users.users.keepalived_script = {
    isSystemUser = true;
    group = "keepalived_script";
  };
  users.groups.keepalived_script = { };

  services.keepalived = {
    enable = true;
    openFirewall = true;
    enableScriptSecurity = true;

    vrrpScripts.responds = {
      script = "${lib.getExe pkgs.curl} --connect-to meow.s3.ex-machina.sophiah.gay:443:[::1]:443 https://meow.s3.ex-machina.sophiah.gay";
      weight = 100;
    };

    vrrpInstances.gateway = {
      interface = config.soph.ex-machina.primaryInterface;
      useVmac = true;
      virtualIps = [
        {
          addr = "2a02:810d:6f87:5980::6:7/64";
        }
      ];
      trackScripts = [ "responds" ];
      virtualRouterId = 67;
      priority = 100;
    };
  };

  services.nginx = {
    enable = true;
    openFirewall = true;
    virtualHosts = {
      "s3.ex-machina.sophiah.gay" = {
        onlySSL = true;

        sslCertificate = config.age.secrets.s3Fullchain.path;
        sslCertificateKey = config.age.secrets.s3Privkey.path;

        locations."/" = {
          proxyPass = "http://${config.services.garage.settings.s3_api.api_bind_addr}";
          extraConfig = ''
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header Host $host;
            proxy_max_temp_file_size 0;
          '';
        };
      };
      "k2v.ex-machina.sophiah.gay" = {
        onlySSL = true;

        sslCertificate = config.age.secrets.k2vFullchain.path;
        sslCertificateKey = config.age.secrets.k2vPrivkey.path;

        locations."/" = {
          proxyPass = "http://${config.services.garage.settings.k2v_api.api_bind_addr}";
          extraConfig = ''
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header Host $host;
            proxy_max_temp_file_size 0;
          '';
        };
      };
    };
  };
}
