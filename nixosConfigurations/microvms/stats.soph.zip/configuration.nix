{ self, config, ... }:
{
  networking.hostName = "stats";
  networking.domain = "soph.zip";

  soph.microvm = {
    enable = true;
    cid = 23;
    varlibStorage = 8192;

    nginx = {
      enable = true;
      private = true;
      privateClientId = "49755caf-2105-4e02-b4b3-73208447522f";

      virtualHosts = {
        "stats.soph.zip" = {
          locations = {
            "/" = {
              proxyPass = "http://localhost:${toString config.services.grafana.settings.server.http_port}";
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
    scrapeConfigs = [
      {
        job_name = "node";
        static_configs =
          let
            nodeExporterConfigurations = builtins.filter (
              name:
              (
                (self.nixosConfigurations.${name}.config.sophices.isla.enable or false)
                && (self.nixosConfigurations.${name}.config.services.prometheus.exporters.node.enable or false)
              )
            ) (builtins.attrNames self.nixosConfigurations);

          in
          [
            {
              targets =
                [ ]
                ++ (map (nodeExporterConfiguration: [
                  "${toString self.nixosConfigurations.${nodeExporterConfiguration}.config.sophices.isla.ip}:${
                    toString
                      self.nixosConfigurations.${nodeExporterConfiguration}.config.services.prometheus.exporters.node.port
                  }"
                ]) nodeExporterConfigurations);
            }
          ];
      }
    ];
  };
}
