{ ... }:
{
  networking.hostName = "r1n4";
  networking.domain = "eu";

  microvm.interfaces = [
    {
      type = "tap";

      # interface name on the host
      id = "br0";

      # Ethernet address of the MicroVM's interface, not the host's
      #
      # Locally administered have one of 2/6/A/E in the second nibble.
      mac = "02:00:00:00:00:14";
      tap.vhost = true;
    }
  ];
}
