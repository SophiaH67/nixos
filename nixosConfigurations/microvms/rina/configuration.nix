{ ... }:
{
  networking.hostName = "r1n4";
  networking.domain = "eu";

  microvm.shares = [
    {
      source = "/nix/store";
      mountPoint = "/nix/.ro-store";
      tag = "ro-store";
      proto = "virtiofs";
    }
  ];
}
