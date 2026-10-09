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

  config =
    let
      ageRecipientFlags =
        "-r "
        + (lib.strings.join " -r " (
          map (a: "\"${a}\"") (
            builtins.filter (
              k: lib.strings.hasPrefix "ssh-ed25519" k
            ) config.users.users.sophia.openssh.authorizedKeys.keys
          )
        ));
    in
    {
      disko.devices = {
        disk.main = {
          imageSize = "109G";
          device = config.soph.ex-machina.primaryDisk;
          type = "disk";
          preCreateHook = ''
            if [ ! -e /tmp/disk-encryption.key ]
            then
              tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 64 > /tmp/disk-encryption.key
            fi

            tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 64 > /tmp/disk-ephemeral-root.key
          '';
          postCreateHook = ''
            mkdir -p /tmpmnt
            mount /dev/disk/by-partlabel/ESP /tmpmnt
            mkdir -p /tmpmnt/secrets
            cat /tmp/disk-encryption.key | ${lib.getExe pkgs.age} ${ageRecipientFlags} > /tmpmnt/secrets/disk-key.age
            ${lib.getExe' pkgs.coreutils-full "shred"} -uv /tmp/disk-encryption.key
            # ${lib.getExe' pkgs.coreutils-full "shred"} -uv /tmp/disk-ephemeral-root.key

            if [ ! -e /tmpmnt/secrets/ssh_host_ed25519_key ]
            then
              ${lib.getExe' pkgs.openssh "ssh-keygen"} -t ed25519 -f /tmpmnt/secrets/ssh_host_ed25519_key -N "" -C "unlock@${config.networking.hostName}"
            fi

            umount /tmpmnt
            rmdir /tmpmnt
          '';
          content = {
            type = "gpt";
            partitions = {
              esp = {
                size = "1G";
                type = "EF00";
                label = "ESP";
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
                  passwordFile = "/tmp/disk-encryption.key";
                  settings.allowDiscards = true;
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
              ephemeral-root = {
                size = "10G";
                content = {
                  type = "luks";
                  name = "ephemeral-root";
                  settings.allowDiscards = false;
                  settings.keyFile = "/tmp/disk-ephemeral-root.key";
                  content = {
                    type = "filesystem";
                    format = "xfs";
                    mountpoint = "/";
                    mountOptions = [
                      "defaults"
                      "noatime"
                      "x-systemd.device-timeout=0"
                    ];
                  };
                };
              };

              nix = {
                size = "16G";
                content = {
                  type = "filesystem";
                  format = "ext4";
                  mountpoint = "/nix";
                  mountOptions = [
                    "defaults"
                    "x-systemd.device-timeout=0"
                  ];
                };
              };

              persist = {
                size = "1G";
                content = {
                  type = "filesystem";
                  format = "ext4";
                  mountpoint = "/persist";
                  mountOptions = [
                    "defaults"
                    "x-systemd.device-timeout=0"
                  ];
                };
              };
            };
          };
        };
      };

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

      services.openssh.hostKeys = [
        {
          path = "/persist/secrets/ssh/ssh_host_ed25519_key";
          type = "ed25519";
        }
      ];

      boot.kernelParams = [
        "rd.luks.options=timeout=0"
        "rootflags=x-systemd.device-timeout=0"
      ];
      boot.initrd = {
        systemd = {
          enable = true;
          emergencyAccess = true;
          extraBin = {
            ip = (lib.getExe' pkgs.iproute2 "ip");
            ping = (lib.getExe' pkgs.iputils "ping");
            openssl = lib.getExe pkgs.openssl;
            cryptsetup = lib.getExe pkgs.cryptsetup;
          };
          mounts = [
            {
              where = "/boot";
              what = "/dev/disk/by-partlabel/ESP";
              requiredBy = [ "sshd.service" ];
              before = [ "sshd.service" ];
              options = "fmask=0177,dmask=0222";
            }
          ];
          services."setup-ephemeral-root" = {
            description = "Set up a new LUKS disk and format it with XFS";
            requiredBy = [
              "initrd.target"
              "systemd-cryptsetup@ephemeral\\x2droot.service"
            ];
            before = [
              "initrd-fs.target"
              "systemd-cryptsetup@ephemeral\\x2droot.service"
            ];
            after = [
              "dev-mapper-encwyptwed.device"
              "local-fs-pre.target"
              "dev-mapper-memorybank\\x2dephemeral\\x2d\\x2droot.device"
            ];
            requires = [ "dev-mapper-memorybank\\x2dephemeral\\x2d\\x2droot.device" ];

            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = "yes";
            };
            unitConfig.DefaultDependencies = false;
            script = ''
              ${lib.getExe pkgs.openssl} rand -hex 64 | dd bs=128 count=1 > /tmp/disk-ephemeral-root.key
              chmod 400 /tmp/disk-ephemeral-root.key
              cat /tmp/disk-ephemeral-root.key | ${lib.getExe pkgs.cryptsetup} luksFormat /dev/mapper/memorybank-ephemeral--root
              cat /tmp/disk-ephemeral-root.key | ${lib.getExe pkgs.cryptsetup} open /dev/mapper/memorybank-ephemeral--root awawawa
              # ${lib.getExe' pkgs.coreutils "shred"} -u /tmp/disk-ephemeral-root.key
              mkfs.xfs /dev/mapper/awawawa
              ${lib.getExe pkgs.cryptsetup} close awawawa
            '';
          };
          network = {
            enable = true;
            networks."10-eth0" = {
              matchConfig.Name = "en*";
              networkConfig = {
                DHCP = "yes";
                IPv6AcceptRA = true;
              };
              ipv6AcceptRAConfig = {
                Token = "eui64";
              };
              linkConfig.RequiredForOnline = "routable";
            };
          };
        };
        supportedFilesystems.vfat = true;
        availableKernelModules = [ "igc" ];
        secrets = lib.mkForce { };
        network = {
          enable = true;
          checkKernelModules.skipModules = [
            "rtw89_8852be"
          ];
          ssh = {
            enable = true;
            port = 2222;
            authorizedKeys = config.users.users.sophia.openssh.authorizedKeys.keys;
            hostKeys = [
              "/boot/secrets/ssh_host_ed25519_key"
            ];
          };
        };
      };
    };
}
