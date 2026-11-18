{
  self,
  config,
  ...
}:
{
  networking.hostName = "stats";
  networking.domain = "soph.zip";

  microvm.mem = 2049;

  soph.microvm = {
    enable = true;
    cid = 23;
    varLibStorage = 8192;

    nginx = {
      enable = true;
      private = true;
      privateClientId = "49755caf-2105-4e02-b4b3-73208447522f";

      virtualHosts = {
        "stats.soph.zip" = {
          http2 = false;
          locations = {
            "/" = {
              proxyPass = "http://localhost:${toString config.services.grafana.settings.server.http_port}";
              iocaine.enable = false;
              proxyWebsockets = true;
            };
            "/prometheus" = {
              proxyPass = "http://127.0.0.1:${toString config.services.prometheus.port}";
            };
          };
        };
      };
    };
  };

  services.prometheus = {
    enable = true;
    globalConfig.scrape_interval = "10s";
    webExternalUrl = "https://stats.soph.zip/prometheus/";
    listenAddress = "127.0.0.1";
    scrapeConfigs = [
      {
        job_name = "node";
        static_configs =
          let
            nodeExporterConfigurationNames = builtins.filter (
              name: (self.nixosConfigurations.${name}.config.services.prometheus.exporters.node.enable or false)
            ) (builtins.attrNames self.nixosConfigurations);
          in
          [
            {
              targets = map (
                nodeExporterConfigurationName:
                let
                  nodeExporterConfiguration = self.nixosConfigurations.${nodeExporterConfigurationName}.config;
                in
                "${nodeExporterConfiguration.networking.hostName}.isla:${toString nodeExporterConfiguration.services.prometheus.exporters.node.port}"
              ) nodeExporterConfigurationNames;
            }
          ];
      }
      {
        job_name = "iocaine";
        static_configs =
          let
            iocaineConfigurationNames = builtins.filter (
              name: (self.nixosConfigurations.${name}.config.soph.microvm.nginx.iocaine.enable or false)
            ) (builtins.attrNames self.nixosConfigurations);
          in
          [
            {
              targets = map (
                iocaineConfigurationName:
                let
                  iocaineConfiguration = self.nixosConfigurations.${iocaineConfigurationName}.config;
                in
                "[${(builtins.elemAt iocaineConfiguration.networking.interfaces.eth0.ipv6.addresses 0).address}]:42042"
              ) iocaineConfigurationNames;
            }
          ];
      }
      {
        job_name = "nginx";
        static_configs =
          let
            nginxConfigurationNames = builtins.filter (
              name: (self.nixosConfigurations.${name}.config.services.prometheus.exporters.nginx.enable or false)
            ) (builtins.attrNames self.nixosConfigurations);
          in
          [
            {
              targets = map (
                nginxConfigurationName:
                let
                  nginxConfiguration = self.nixosConfigurations.${nginxConfigurationName}.config;
                in
                "[${(builtins.elemAt nginxConfiguration.networking.interfaces.eth0.ipv6.addresses 0).address}]:${toString nginxConfiguration.services.prometheus.exporters.nginx.port}"
              ) nginxConfigurationNames;
            }
          ];
      }
      {
        job_name = "akkoma";
        scheme = "https";
        metrics_path = "/api/v1/akkoma/metrics";
        authorization.credentials = "HlZPxbw5y0nfjS7-jWyndCKckMtssjk59QkeCBcn7z4";
        static_configs = [
          {
            targets = [ "fedi.soph.zip:443" ];
          }
        ];
      }
    ];
  };

  age.secrets."stats-grafana-secret-key" = {
    file = ../../../secrets/stats-grafana-secret-key.age;
    mode = "444";
  };

  age.secrets."microvm-2a5f8e55-f6f6-4583-bfd5-6d077eabbe42-oauth2keyfile" = {
    mode = "444";
    file = ../../../secrets/microvm-2a5f8e55-f6f6-4583-bfd5-6d077eabbe42-oauth2keyfile.age;
  };

  services.postgresql.enable = true;
  services.grafana = {
    enable = true;
    configurePostgres = true;
    settings = {
      "auth.generic_oauth" = rec {
        enabled = true;
        allow_assign_grafana_admin = true;
        allow_sign_up = true;
        api_url = "https://xn--15qt0w.xn--55q89qy6p.com/api/oidc/userinfo";
        auth_url = "https://xn--15qt0w.xn--55q89qy6p.com/authorize";
        auto_login = true;
        client_id = "2a5f8e55-f6f6-4583-bfd5-6d077eabbe42";
        client_secret = "$__file{${config.age.secrets."microvm-${client_id}-oauth2keyfile".path}}";
        disable_login_form = true;
        icon = "signin";
        name = "公民身份识别系统";
        oauth_allow_insecure_email_lookup = true;
        use_refresh_token = true;
        role_attribute_path = "contains(groups[*], 'grafana_admin') && 'GrafanaAdmin' || contains(groups[*], 'grafana') && 'Editor'";
        role_attribute_strict = true;
        scopes = "openid email groups profile";
        token_url = "https://xn--15qt0w.xn--55q89qy6p.com/api/oidc/token";
      };
      server = {
        http_addr = "127.0.0.1";
        http_port = 3000;
        enforce_domain = true;
        enable_gzip = true;
        domain = "stats.soph.zip";
        root_url = "https://stats.soph.zip/";
      };
      security = {
        admin_password = "password"; # Since oauth-only login, shouldn't matter
        secret_key = "$__file{${config.age.secrets."stats-grafana-secret-key".path}}";
      };
    };

    provision = {
      enable = true;
      datasources.settings.datasources = [
        {
          name = "Prometheus";
          type = "prometheus";
          url = "http://${config.services.prometheus.listenAddress}:${toString config.services.prometheus.port}/prometheus/";
          isDefault = true;
          editable = false;
        }
      ];
    };
  };
}
