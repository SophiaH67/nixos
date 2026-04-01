{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

  systemd.network.networks."10-lan-bridge".networkConfig.Address = [
    "2a02:810d:6f83:ad00:b0c1::3/64"
  ];
  networking.interfaces.br0.ipv4.addresses = [
    {
      address = "192.168.178.213";
      prefixLength = 24;
    }
  ];

  networking.hostName = "emir-zwei";
  networking.domain = "ex-machina.sophiah.gay";
}
