{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophices.tor.enable = lib.mkEnableOption "Soph Tor";

  config = lib.mkIf config.sophices.tor.enable {
    systemd.services.arti = {
      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" ];
      requires = [ "network-online.target" ];
      serviceConfig = {
        StateDirectory = "arti";
        ExecStart = "${lib.getExe pkgs.arti} proxy -c ${./config.toml}";
        DynamicUser = true;
        Environment = [
          "HOME=%S/arti"
        ];
      };
    };

    environment.systemPackages = with pkgs; [
      torsocks
    ];
  };
}
