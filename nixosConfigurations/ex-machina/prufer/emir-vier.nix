{
  imports = [ ./common.nix ];

  networking.hostName = "emir-vier";

  soph.ex-machina = {
    primaryDisk = "/dev/disk/by-id/ata-Samsung_SSD_870_EVO_250GB_S61WNJ0R301973X";
    primaryInterface = "enp3s0";
  };

  disko.devices.lvm_vg.memorybank.lvs.garage-data.size = "180G";
}
