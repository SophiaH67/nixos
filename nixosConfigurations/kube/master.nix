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

    virtualIp = lib.mkOption {
      type = lib.types.str;
      description = "The IP address of the initial master node to join. Only used if init is false.";
      default = "2a02:810d:6f83:ad00:b0c1::67";
    };

    nodeIp = lib.mkOption {
      type = lib.types.str;
      description = "The IP address of this node.";
      default =
        (builtins.elemAt config.systemd.network.networks."10-lan-bridge".networkConfig.Address 0).address;
    };
  };

  config = lib.mkIf cfg.enable {
    soph.base.enable = true;

    systemd.network.networks."10-lan" = {
      matchConfig.Name = [
        "enp3s0"
        "vm-*"
      ];
      networkConfig = {
        Bridge = "br0";
      };
    };

    systemd.network.netdevs."br0" = {
      netdevConfig = {
        Name = "br0";
        Kind = "bridge";
      };
    };

    systemd.network.networks."10-lan-bridge" = {
      matchConfig.Name = "br0";
      networkConfig = {
        Address = [ ];
        Gateway = "fe80::62b5:8dff:fe35:2b08";
        DNS = [ "::1" ];
      };
      linkConfig.RequiredForOnline = "routable";
    };

    networking.useNetworkd = true;
    users.mutableUsers = false;

    environment.systemPackages = [
      pkgs.cryptsetup
    ];
  };
}
