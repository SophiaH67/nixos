{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.services.ex-machina;
in
{
  imports = [ ./common.nix ];

  options.services.ex-machina = {
    enable = lib.mkEnableOption "ex-machina";

    init = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether this build will initialise the cluster.";
    };
  };

  config = lib.mkIf cfg.enable {
    soph.base.enable = true;
    networking.useDHCP = false;

    systemd.network = {
      enable = true;

      netdevs = {
        # Create the bridge interface
        "20-br0" = {
          netdevConfig = {
            Kind = "bridge";
            Name = "br0";
          };
        };
      };

      networks = {
        "30-enp3s0" = {
          matchConfig.Name = "enp3s0";
          networkConfig.Bridge = "br0";
          linkConfig.RequiredForOnline = "enslaved";
        };

        "40-br0-dhcp" = {
          matchConfig.Name = "br0";
          networkConfig.DHCP = "yes";

          bridgeConfig = { };
        };
      };
    };

    users.mutableUsers = false;

    environment.systemPackages = [
      pkgs.cryptsetup
    ];
  };
}
