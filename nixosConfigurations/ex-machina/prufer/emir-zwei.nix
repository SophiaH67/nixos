{
  imports = [ ./common.nix ];

  networking.hostName = "emir-zwei";

  soph.ex-machina = {
    primaryDisk = "/dev/nvme0n1";
    primaryInterface = "enp3s0";
  };

  disko.devices.lvm_vg.memorybank.lvs.garage-data.size = "800G";
}
