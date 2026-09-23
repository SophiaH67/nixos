{
  imports = [ ../common.nix ];

  disko.devices.lvm_vg.memorybank.lvs.ceph = {
    size = "64G";
  };

  networking.domain = "prufer.ex-machina.sophiah.gay";
}
