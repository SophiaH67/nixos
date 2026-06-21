{
  config,
  lib,
  ...
}:
{
  options.sophices.tor.enableIslaRelay = lib.mkEnableOption "Whether to expose a relay over isla";

  config = lib.mkIf config.sophices.tor.enableIslaRelay {
    services.tor = {
      relay = {
        enable = true;
        role = "private-bridge";
      };
      settings.ORPort = 58362;
    };

    networking.firewall.interfaces.isla0.allowedTCPPorts = [ config.services.tor.settings.ORPort ];

    assertions = [
      {
        assertion = config.sophices.isla.enable;
        message = "sophices.tor.enableIslaRelay requires sophices.isla.enable";
      }
    ];
  };
}
