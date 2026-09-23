{
  pkgs,
  lib,
  config,
  ...
}:
{
  options.soph.ex-machina.primaryDisk = lib.mkOption {
    type = lib.types.str;
    example = "/dev/sda";
  };
  options.soph.ex-machina.primaryInterface = lib.mkOption {
    type = lib.types.str;
    example = "enp1s0";
  };

  config = {
    disko.devices = {
      disk.main = {
        device = config.soph.ex-machina.primaryDisk;
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            boot = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
              };
            };
            root = {
              size = "100%";
              content = {
                type = "luks";
                name = "encwyptwed";
                settings.allowDiscards = true;
                enrollFido2 = true;
                enrollRecovery = false;
                content = {
                  type = "lvm_pv";
                  vg = "memorybank";
                };
              };
            };
          };
        };
      };

      lvm_vg = {
        memorybank = {
          type = "lvm_vg";
          lvs = {
            root = {
              size = "100%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
                mountOptions = [
                  "defaults"
                ];
              };
            };
            ceph = {
              size = "64G";
            };
          };
        };
      };
    };

    virtualisation.vmVariantWithDisko.disko.devices.disk.main.content.partitions.root.content.enrollFido2 =
      lib.mkForce false;

    systemd.network = {
      enable = true;
      networks = {
        "50-base-link" = {
          matchConfig.Name = config.soph.ex-machina.primaryInterface;
          linkConfig.RequiredForOnline = "yes";
          networkConfig = {
            DHCP = "no";
            IPv6AcceptRA = true;
          };
          ipv6AcceptRAConfig = {
            Token = "eui64";
          };
        };

        "60-kurasuta" = {
          matchConfig.Name = "kurasuta";

          address = [
            "fd32::1/128"
          ];
        };
      };
    };

    boot.loader.efi.canTouchEfiVariables = true;

    soph.base.enable = true;
    soph.base.internet = false;
  };
}
