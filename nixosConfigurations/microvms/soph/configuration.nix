{ ... }:
{
  soph.microvm = {
    enable = true;
    cid = 67;

    nginx.enable = true;
  };
  microvm.hotplugMem = 4096;
  microvm.vcpu = 4;

  networking.hostName = "soph";
  networking.domain = "zip";
}
