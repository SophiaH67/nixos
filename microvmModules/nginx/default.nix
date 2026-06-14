{
  config,
  lib,
  self,
  inputs,
  ...
}:
{
  options.soph.microvm.nginx.enable = lib.mkEnableOption "Soph MicroVM Nginx";
  options.soph.microvm.nginx.virtualHosts = lib.mkOption {
    description = "virtualHosts to wrap and add";
    default = { };
  };
  options.soph.microvm.nginx.private = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Only allow connections from private ips";
  };
  options.soph.microvm.nginx.privateClientId = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    description = "Only allow connections from private ips";
  };
  options.soph.microvm.nginx.iocaine.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Enable iocaine";
  };

  imports = [ inputs.nixocaine.nixosModules.default ];

  config = lib.mkIf config.soph.microvm.nginx.enable {
    security.acme = {
      acceptTerms = true;
      defaults.email = "acme@sophiah.gay";
    };

    fileSystems."/var/lib/acme" = {
      depends = [
        "/persist"
      ];
      device = "/persist/acme";
      fsType = "none";
      options = [
        "bind"
      ];
    };

    systemd.services.ensureAcmeDir = {
      description = "Ensure existence of the acme dir";
      script = ''
        mkdir -p /persist/acme
      '';
      before = [ "var-lib-acme.mount" ];
      after = [ "persist.mount" ];
    };

    age.secrets = lib.mkIf (config.soph.microvm.nginx.privateClientId != null) {
      "microvm-${config.soph.microvm.nginx.privateClientId}-oauth2keyfile" = {
        file = ../../secrets/microvm-${config.soph.microvm.nginx.privateClientId}-oauth2keyfile.age;
      };

      "microvm-${config.soph.microvm.nginx.privateClientId}-cookiesecret" = {
        file = ../../secrets/microvm-${config.soph.microvm.nginx.privateClientId}-cookiesecret.age;
      };
    };

    services.oauth2-proxy = lib.mkIf (config.soph.microvm.nginx.privateClientId != null) {
      enable = true;
      reverseProxy = true;
      approvalPrompt = "auto";
      extraConfig = {
        code-challenge-method = "S256";
      };
      provider = "oidc";
      loginURL = "https://xn--15qt0w.xn--55q89qy6p.com/authorize";
      clientID = config.soph.microvm.nginx.privateClientId;
      clientSecretFile =
        config.age.secrets."microvm-${config.soph.microvm.nginx.privateClientId}-oauth2keyfile".path;
      oidcIssuerUrl = "https://xn--15qt0w.xn--55q89qy6p.com";
      email.domains = [ "*" ];
      cookie.expire = "1h";
      cookie.secretFile =
        config.age.secrets."microvm-${config.soph.microvm.nginx.privateClientId}-cookiesecret".path;
    };

    # For some reason master-slave communication over v4 works but not over v6
    networking.extraHosts = lib.mkIf (
      config.soph.microvm.nginx.privateClientId != null
    ) "10.51.128.5 xn--15qt0w.xn--55q89qy6p.com";

    services.nginx = {
      enable = true;

      recommendedGzipSettings = true;
      recommendedOptimisation = true;
      recommendedProxySettings = true;
      recommendedTlsSettings = true;

      appendHttpConfig = ''
        variables_hash_bucket_size 512;
      ''
      + (lib.strings.join "\n" (
        map (
          vhostName:
          (lib.strings.join "\n" (
            map
              (locationName: ''
                map $request_method $upstream_location_${builtins.hashString "sha1" (vhostName + locationName)} {
                  GET      http://127.0.0.1:42069;
                  HEAD     http://127.0.0.1:42069;
                  default  ${
                    config.soph.microvm.nginx.virtualHosts.${vhostName}.locations.${locationName}.proxyPass
                      or "http://127.0.0.1:42069"
                  };
                }
              '')
              (
                builtins.filter (
                  location:
                  config.soph.microvm.nginx.virtualHosts.${vhostName}.locations.${location}.iocaine.enable
                    or config.soph.microvm.nginx.iocaine.enable
                ) (builtins.attrNames config.soph.microvm.nginx.virtualHosts.${vhostName}.locations)
              )
          ))
        ) (builtins.attrNames config.soph.microvm.nginx.virtualHosts)
      ));

      virtualHosts = lib.mapAttrs (
        name: vhostConfig:
        (lib.attrsets.recursiveUpdate
          {
            enableACME = true;
            forceSSL = true;
            extraConfig = ''
              recursive_error_pages on;
            '';
          }
          {
            locations =
              lib.attrsets.recursiveUpdate
                (lib.attrsets.recursiveUpdate
                  (builtins.listToAttrs (
                    map (
                      locationName:
                      let
                        locationConfig = vhostConfig.locations.${locationName};
                      in
                      {
                        name =
                          if (locationConfig.iocaine.enable or config.soph.microvm.nginx.iocaine.enable) then
                            "@fallback-${builtins.hashString "sha1" locationName}"
                          else
                            locationName;
                        value = (
                          lib.attrsets.recursiveUpdate (removeAttrs locationConfig [ "iocaine" ]) {
                            extraConfig =
                              ""
                              + (
                                if config.soph.microvm.nginx.private then
                                  (
                                    ''
                                      allow 2a02:810d:6f87:5964::/64;
                                      allow 2a02:810d:6f87:5951::/64;
                                      deny all;
                                    ''
                                    + (
                                      if (config.soph.microvm.nginx.privateClientId != null) then
                                        ''
                                          # https://oauth2-proxy.github.io/oauth2-proxy/configuration/integrations/nginx?_highlight=ng#configuring-for-use-with-the-nginx-auth_request-directive
                                          auth_request /oauth2/auth;
                                          error_page 401 = @oauth2_signin;

                                          auth_request_set $auth_cookie $upstream_http_set_cookie;
                                          add_header Set-Cookie $auth_cookie;

                                          auth_request_set $auth_cookie_name_upstream_1 $upstream_cookie_auth_cookie_name_1;

                                          if ($auth_cookie ~* "(; .*)") {
                                            set $auth_cookie_name_0 $auth_cookie;
                                            set $auth_cookie_name_1 "auth_cookie_name_1=$auth_cookie_name_upstream_1$1";
                                          }

                                          # Send both Set-Cookie headers now if there was a second part
                                          if ($auth_cookie_name_upstream_1) {
                                            add_header Set-Cookie $auth_cookie_name_0;
                                            add_header Set-Cookie $auth_cookie_name_1;
                                          }
                                        ''
                                      else
                                        ""
                                    )
                                  )
                                else
                                  ""
                              );
                          }
                        );
                      }
                    ) (builtins.attrNames vhostConfig.locations)
                  ))
                  (
                    if (config.soph.microvm.nginx.privateClientId != null) then
                      {
                        "/oauth2/" = {
                          proxyPass = "http://127.0.0.1:4180";
                          extraConfig = ''
                            allow 2a02:810d:6f87:5964::/64;
                            allow 2a02:810d:6f87:5951::/64;
                            deny all;

                            proxy_set_header X-Auth-Request-Redirect $scheme://$host$request_uri;
                          '';
                        };

                        "/oauth2/auth" = {
                          proxyPass = "http://127.0.0.1:4180";
                          extraConfig = ''
                            allow 2a02:810d:6f87:5964::/64;
                            allow 2a02:810d:6f87:5951::/64;
                            deny all;

                            proxy_set_header X-Forwarded-Uri  $request_uri;
                            proxy_set_header Content-Length   "";
                            proxy_pass_request_body           off;
                          '';
                        };

                        "@oauth2_signin" = {
                          return = "302 /oauth2/sign_in?rd=$scheme://$host$request_uri";
                        };
                      }
                    else
                      { }
                  )
                )

                (
                  builtins.listToAttrs (
                    map
                      (locationName: {
                        name = locationName;
                        value = {
                          extraConfig = ''
                            proxy_cache off;
                            proxy_intercept_errors on;
                            proxy_set_header Host $host;
                            proxy_pass $upstream_location_${builtins.hashString "sha1" (name + locationName)};

                            error_page 421 = @fallback-${builtins.hashString "sha1" locationName};
                          '';
                        };
                      })
                      (
                        builtins.filter (
                          location:
                          vhostConfig.locations.${location}.iocaine.enable or config.soph.microvm.nginx.iocaine.enable
                        ) (builtins.attrNames vhostConfig.locations)
                      )
                  )
                );
          }
        )
      ) config.soph.microvm.nginx.virtualHosts;
    };

    networking.firewall.allowedTCPPorts = [
      80
      443
    ];

    networking.firewall.extraInputRules =
      let
        statsIp = self.nixosConfigurations.microvm-stats-soph-zip.config.soph.microvm.ip;
      in
      ''
        ip6 saddr { ${statsIp} } tcp dport 42042 accept
        ip6 saddr { ${statsIp} } tcp dport ${toString config.services.prometheus.exporters.nginx.port} accept
      '';

    # iocaine keeps very basic state and metrics
    soph.microvm.varlibStorage = lib.mkDefault 64;
    services.iocaine = {
      enable = config.soph.microvm.nginx.iocaine.enable;
      config = {
        server.default = {
          bind = "127.0.0.1:42069";
          mode = "http";
          use.handler-from = "default";
          use.metrics = "metrics";
        };
        server.metrics = {
          bind = "[::]:42042";
          mode = "prometheus";
          persist-path = "qmk-metrics.json";
          persist-interval = "1h";
        };
        handler.default = {
          config = {
            "ai-robots-txt-path" = "${inputs.ai-robots-txt}/robots.json";
            sources = {
              "training-corpus" = [
                (builtins.fetchurl {
                  url = "https://archive.org/download/GeorgeOrwells1984/1984_djvu.txt";
                  sha256 = "sha256-9R1PTa8yDtkfH+4rU5BF62ee73irhd3VYX1QB5KU+ZU=";
                })
                (builtins.fetchurl {
                  url = "https://ia803102.us.archive.org/2/items/Manifesto_201807/Manifesto_djvu.txt";
                  sha256 = "sha256-Uxz78qm5l4wN/9iIof0jMQ7qcXJ8Ld0Nxh1hiPLwf+0=";
                })
                (builtins.fetchurl {
                  url = "https://archive.org/download/ost-english-brave_new_world_aldous_huxley/Brave_New_World_Aldous_Huxley_djvu.txt";
                  sha256 = "sha256-6WkaO/3zQIezGzJDp4QjglikiTZTxgo0P4MEff2mdcY=";
                })
              ];
              "wordlists" = [
                (builtins.fetchurl {
                  url = "https://git.savannah.gnu.org/cgit/miscfiles.git/plain/web2";
                  sha256 = "sha256-KSmJWrP+x4xpY+vly7NJP+T8nhHroJWlInh7ivxTqGM=";
                })
              ];
            };
          };
        };
      };
    };

    services.prometheus.exporters.nginx = {
      enable = true;
      listenAddress = "[::]";
      constLabels = [ "hostname=${config.networking.fqdn}" ];
    };
    services.nginx.statusPage = true;
  };
}
