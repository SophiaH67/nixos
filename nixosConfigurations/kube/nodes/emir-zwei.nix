{ self, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;

  networking.hostName = "emir-zwei";
  networking.domain = "ex-machina.sophiah.gay";
}
