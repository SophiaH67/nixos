{
  lib,
  config,
  slib,
  ...
}:
{
  options.sophices.syncthing.enable = lib.mkEnableOption "Soph Syncthing";

  config = lib.mkIf config.sophices.syncthing.enable {
    networking.firewall.extraInputRules =
      slib.getConfigurationsListWheres [
        (i: i.value.config.sophices.syncthing.enable or false)
        (i: i.value.config.sophices.isla.enable or false)
      ]
      |> map (n: n.value.config.sophices.isla.ip)
      |> map (ip: "iifname isla0 ip6 saddr ${ip} tcp dport 59500 accept")
      |> lib.strings.join "\n";
  };
}
