{
  imports = [ ./common.nix ];

  networking.hostName = "emir-drei";

  soph.ex-machina = {
    primaryDisk = "/dev/disk/by-id/ata-ST1000LM014-1EJ164_W772GN32";
    primaryInterface = "enp5s0";
  };

  disko.devices.lvm_vg.memorybank.lvs.garage-data.size = "800G";
}
