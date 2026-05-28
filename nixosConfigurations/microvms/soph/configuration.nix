{ ... }:
{
  soph.microvm = {
    enable = true;
    cid = 67;

    nginx.enable = true;
  };
  microvm.vcpu = 4;

  networking.hostName = "soph";
  networking.domain = "zip";
}
