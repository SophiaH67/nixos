{ pkgs, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

  networking.interfaces.br0.ipv6.addresses = [
    {
      address = "2a02:810d:6f83:ad00:b0c1::2";
      prefixLength = 64;
    }
  ];
  networking.interfaces.br0.ipv4.addresses = [
    {
      address = "192.168.178.212";
      prefixLength = 24;
    }
  ];

  networking.hostName = "emir-eins";
  networking.domain = "ex-machina.sophiah.gay";

  # So microvms can be managed through this
  environment.etc."current-nixos".source =
    pkgs.runCommand "current-nixos-in-git"
      {
        buildInputs = with pkgs; [ git ];
        src = ../../..;
      }
      ''
        mkdir $out
        cd $out
        git init
        cp -r $src/* $out/
        git add .
        git -c user.name=nixbuild -c user.email=nixbuild@xn--55q89qy6p.com commit -m "nixos"
      '';
}
