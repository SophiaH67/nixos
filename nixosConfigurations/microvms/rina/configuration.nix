{ ... }:
{
  imports = [ ../common.nix ];
  microvm.vsock.cid = 14;

  networking.hostName = "r1n4";
  networking.domain = "eu";
}
