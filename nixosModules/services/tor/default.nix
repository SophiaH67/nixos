{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ./relay.nix ];

  options.sophices.tor.enable = lib.mkEnableOption "Soph Tor";

  config = lib.mkIf config.sophices.tor.enable {
    services.tor = {
      enable = true;
      client = {
        enable = true;
        socksListenAddress = {
          IsolateDestAddr = true;
          addr = "[::1]";
          port = 9050;
        };
      };
    };

    environment.systemPackages = with pkgs; [
      torsocks
    ];
  };
}
