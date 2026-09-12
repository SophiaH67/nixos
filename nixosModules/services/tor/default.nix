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
      settings.Bridge = lib.mkIf config.sophices.isla.enable "[fd31:a15a::d66a]:58362";
      client = {
        enable = true;
        socksListenAddress = {
          IsolateDestAddr = true;
          IsolateDestPort = true;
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
