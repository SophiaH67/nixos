{ ... }:
{
  networking.hostName = "r1n4";
  networking.domain = "eu";

  microvm.interfaces = [
    {
      type = "tap";
      id = "vm-a1";
      mac = "02:00:00:00:00:01";
      tap.vhost = true; # Enable vhost-net (~10 Gbps vs ~1.5 Gbps)
    }
  ];

  microvm.shares = [
    {
      source = "/nix/store";
      mountPoint = "/nix/.ro-store";
      tag = "ro-store";
      proto = "virtiofs";
    }
  ];
}
