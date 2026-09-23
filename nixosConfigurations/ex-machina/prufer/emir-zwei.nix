{
  imports = [ ./common.nix ];

  networking.hostName = "emir-zwei";

  soph.ex-machina = {
    primaryDisk = "/dev/nvme0n1";
    primaryInterface = "enp3s0";
  };
}
