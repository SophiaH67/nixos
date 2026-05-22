{ ... }:
{
  imports = [ ../common.nix ];
  microvm.vsock.cid = 67;
  microvm.hotplugMem = 4096;
  microvm.vcpu = 4;

  networking.hostName = "soph";
  networking.domain = "zip";
}
