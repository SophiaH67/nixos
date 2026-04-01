{ ... }:
{
  networking.hostName = "r1n4";
  networking.domain = "eu";

  microvm.interfaces = [
    {
      type = "macvtap";
      id = "vm-rina";
      macvtap = {
        link = "br0";
        mode = "bridge";
      };
      mac = "02:00:00:00:00:04";
    }
  ];
}
