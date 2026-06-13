{ lib, ... }:
{
  sophices.builder.enable = true;

  soph.base.enable = true;

  nix.settings.max-jobs = lib.mkForce 1;

  swapDevices = [
    {
      device = "/swapfile";
      size = 32 * 1024;
    }
  ];

  networking.useNetworkd = true;
}
