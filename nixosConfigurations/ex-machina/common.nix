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

      randomPipe = "${lib.getExe pkgs.openssl} rand -hex 128 | dd bs=256 count=1";
    in
    {
      home-manager.users.sophia.age.enable = lib.mkForce false;
      systemd.network.wait-online.enable = false;
      # userborn not because I like it but because agenix tries to be smart about everything and thus does not expose the options I want directly
      services.userborn.enable = true;
      systemd.services."agenix-install-secrets" = {
        requires = [ "persist.mount" ];
        after = [ "persist.mount" ];
        # I don't use it for userborn and it breaks like this so
        before = lib.mkForce [ ];
      };
      nix.settings.auto-optimise-store = true;
      nix.gc.automatic = lib.mkForce true;
      boot.loader.systemd-boot.configurationLimit = lib.mkForce 2;
      disko.devices = {
        disk.main = {
          imageSize = "109G";
          device = config.soph.ex-machina.primaryDisk;
          type = "disk";
          preCreateHook = ''
            if [ ! -e /tmp/disk-encryption.key ]
            then
              ${randomPipe} > /tmp/disk-encryption.key
            fi

            ${randomPipe} > /tmp/disk-ephemeral-root.key
          '';
          postCreateHook = ''
            mkdir -p /tmpmnt
            mount /dev/disk/by-partlabel/ESP /tmpmnt
            mkdir -p /tmpmnt/secrets

            ${randomPipe} > /tmp/new-intermittent.key
            ${lib.getExe pkgs.openssl} enc -e -aes-256-cbc -pbkdf2 -iter 100000 -salt -in /tmp/disk-encryption.key -out /tmpmnt/secrets/disk-key.aes256 -pass file:/tmp/new-intermittent.key
            ${lib.getExe pkgs.age} --encrypt ${ageRecipientFlags} -o /tmpmnt/secrets/disk-intermittent.age /tmp/new-intermittent.key
            ${lib.getExe' pkgs.coreutils "shred"} -uv /tmp/disk-encryption.key
            # ${lib.getExe' pkgs.coreutils "shred"} -uv /tmp/disk-ephemeral-root.key
            ${lib.getExe' pkgs.coreutils "shred"} -uv /tmp/new-intermittent.key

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
                  settings.keyFile = "/tmp/disk-encryption.key";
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
          emergencyAccess = true;
          extraBin = {
            ip = (lib.getExe' pkgs.iproute2 "ip");
            ping = (lib.getExe' pkgs.iputils "ping");
            openssl = lib.getExe pkgs.openssl;
            cryptsetup = lib.getExe pkgs.cryptsetup;
            age = lib.getExe pkgs.age;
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
          units."dev-memorybank-ephemeral\\x2droot.device".text = ''
            # Soph manual override for this device
            [Unit]
            JobRunningTimeoutSec=0
          '';
          units."dev-mapper-memorybank\\x2dephemeral\\x2d\\x2droot.device".text = ''
            # Soph manual override for this device
            [Unit]
            JobRunningTimeoutSec=0
          '';
          services."decrypt-key" = {
            requiredBy = [
              "systemd-cryptsetup@encwyptwed.service"
              "cryptsetup-pre.target"
            ];
            before = [ "systemd-cryptsetup@encwyptwed.service" ];
            script = ''
              while [ ! -f /tmp/intermittent.key ]; do
                  sleep 1
              done

              ${lib.getExe pkgs.openssl} enc -d -aes-256-cbc -pbkdf2 -iter 100000 -salt -in /boot/secrets/disk-key.aes256 -out /tmp/disk-encryption.key -pass file:/tmp/intermittent.key
              ${lib.getExe' pkgs.coreutils "shred"} -u /tmp/intermittent.key
              ${randomPipe} > /tmp/new-intermittent.key
              ${lib.getExe pkgs.openssl} enc -e -aes-256-cbc -pbkdf2 -iter 100000 -salt -in /tmp/disk-encryption.key -out /boot/secrets/disk-key.aes256 -pass file:/tmp/new-intermittent.key
              ${lib.getExe' pkgs.coreutils "shred"} /boot/secrets/disk-intermittent.age
              ${lib.getExe pkgs.age} --encrypt ${ageRecipientFlags} -o /boot/secrets/disk-intermittent.age /tmp/new-intermittent.key
              ${lib.getExe' pkgs.coreutils "shred"} -u /tmp/new-intermittent.key
            '';
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = "yes";
            };
            unitConfig.DefaultDependencies = false;
          };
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
            requires = [
              "cryptsetup-pre.target"
              "dev-mapper-memorybank\\x2dephemeral\\x2d\\x2droot.device"
            ];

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
        availableKernelModules = [
          "igc"
          "r8169"
        ];
        secrets = lib.mkForce { };
        network = {
          enable = true;
          checkKernelModules.skipModules = [
            "rtw89_8852be"
            "ath9k"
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
