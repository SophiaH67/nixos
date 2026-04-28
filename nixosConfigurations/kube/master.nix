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

    networking.bridges = {
      "br0" = {
        interfaces = [ "enp3s0" ];
      };
    };

    users.mutableUsers = false;

    environment.systemPackages = [
      pkgs.cryptsetup
    ];
  };
}
