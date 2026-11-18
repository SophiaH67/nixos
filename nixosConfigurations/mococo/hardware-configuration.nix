{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "ahci"
    "usbhid"
  ];
  boot.initrd.kernelModules = [ "dm-snapshot" ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];
  boot.blacklistedKernelModules = [
    "nova_core"
    "nouveau"
  ];
  boot.kernelPackages =
    let
      zfsCompatibleKernelPackages = lib.filterAttrs (
        name: kernelPackages:
        (builtins.match "linux_[0-9]+_[0-9]+" name) != null
        && (builtins.tryEval kernelPackages).success
        && (!kernelPackages.${config.boot.zfs.package.kernelModuleAttribute}.meta.broken)
      ) pkgs.linuxKernel.packages;
      latestKernelPackage = lib.last (
        lib.sort (a: b: (lib.versionOlder a.kernel.version b.kernel.version)) (
          builtins.attrValues zfsCompatibleKernelPackages
        )
      );
    in
    latestKernelPackage;
  networking.hostId = "9c28ba10"; # Needed for zfs

  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia-container-toolkit.enable = true;
  hardware.nvidia = {
    modesetting.enable = true;
    nvidiaSettings = true;
    open = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  fileSystems."/" = {
    device = "Fuwawa/local/root";
    fsType = "zfs";
  };

  fileSystems."/nix" = {
    device = "Fuwawa/local/nix";
    fsType = "zfs";
  };

  fileSystems."/persist" = {
    device = "Fuwawa/local/persist";
    fsType = "zfs";
    neededForBoot = true;
  };
  fileSystems."/var/lib" = {
    device = "Fuwawa/local/persist/services";
    fsType = "zfs";
  };
  fileSystems."/var/cache/ccache" = {
    device = "Fuwawa/local/persist/ccache";
    fsType = "zfs";
  };

  fileSystems."/Fuwawa/media/music/shared/Tracks" = {
    device = "/Fuwawa/home/sophia/sync/Tracks";
    fsType = "none";
    options = [ "bind" ];
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/B1F1-7CDC";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  fileSystems."/mnt/user" = {
    device = "overlay";
    fsType = "overlay";
    depends = [ "/persist" ];
    options = [
      "lowerdir=/Fuwawa/old/acache:/Fuwawa/old/disk1:/Fuwawa/old/disk2:/Fuwawa/old/disk3:/Fuwawa/old/disk4:/Fuwawa/old/disk5:/Fuwawa/old/disk6"
    ];
  };

  swapDevices = [
    {
      device = "/dev/disk/by-id/ata-WDC_WDS500G2B0A-00SM50_21410T453214-part3";
      randomEncryption.enable = true;
      options = [ "discard" ];
    }
  ];

  systemd.enableEmergencyMode = false;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  boot.zfs.forceImportRoot = false;
}
