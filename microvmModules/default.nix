{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./nginx
  ];

  options.soph.microvm.enable = lib.mkEnableOption "Soph MicroVM";
  options.soph.microvm.cid = lib.mkOption {
    type = lib.types.number;
    description = "Soph MicroVM C-id";
  };
  options.soph.microvm.storage = lib.mkOption {
    type = lib.types.number;
    description = "Soph MicroVM Storage (MB)";
    default = 128;
  };
  options.soph.microvm.varLibStorage = lib.mkOption {
    type = lib.types.number;
    description = "Soph varLib MicroVM Storage (MB) (0 = disabled)";
    default = 0;
  };
  options.soph.microvm.varCacheStorage = lib.mkOption {
    type = lib.types.number;
    description = "Soph varcache MicroVM Storage (MB) (0 = disabled)";
    default = 0;
  };
  options.soph.microvm.ip = lib.mkOption {
    type = lib.types.str;
    description = "IP Address of VM";
    default = "2a02:810d:6f87:5980:31c3:0::${toString (config.microvm.vsock.cid or 0)}";
  };

  config = lib.mkIf config.soph.microvm.enable {
    # -=-=-=- Networking -=-=-=-
    networking.usePredictableInterfaceNames = false;
    microvm.interfaces = [
      {
        type = "tap";
        id = "vm-${toString (config.microvm.vsock.cid or 0)}";
        mac = "02:00:00:00:00:${lib.strings.fixedWidthNumber 2 (config.microvm.vsock.cid or 0)}";
        tap.vhost = true;
      }
    ];
    microvm.vsock.ssh.enable = true;
    microvm.vsock.cid = config.soph.microvm.cid;
    microvm.binScripts.tap-up = lib.mkAfter (
      lib.concatMapStringsSep "\n" (interface: ''
        ${lib.getExe' pkgs.iproute2 "ip"} link set dev '${interface.id}' master 'br0'
      '') (config.microvm.interfaces or [ ])
    );
    microvm.registerWithMachined = true;
    networking.nameservers = [
      "2620:fe::9"
      "149.112.112.112"
    ];

    # -=-=-=- Login -=-=-=-
    services.openssh.enable = true;
    services.openssh.settings.PermitRootLogin = "yes";

    users.users.root = {
      hashedPassword = "$y$j9T$eOhLDBsaxbTWjecwf4JsB/$rC35fLav.QiMeutzGxQlvmDNYC5NiXXZBkqi15qAOG0";
      openssh.authorizedKeys.keyFiles = [
        ../secrets/id_ed25519_sk.pub
        ../secrets/t2.id_ed25519_sk.pub
      ];
    };

    # -=-=-=- Persistence -=-=-=-
    microvm.shares = [
      {
        source = "/nix/store";
        mountPoint = "/nix/.ro-store";
        readOnly = true;
        tag = "ro-store";
        proto = "virtiofs";
      }
    ];
    microvm.volumes = [
      {
        image = "/persist/${config.networking.hostName}-persist.qcow2";
        mountPoint = "/persist";
        size = config.soph.microvm.storage;
        imageType = "qcow2";
      }
    ]
    ++ lib.optional (config.soph.microvm.varLibStorage != 0) {
      image = "/persist/${config.networking.hostName}-varlib.qcow2";
      mountPoint = "/var/lib";
      size = config.soph.microvm.varLibStorage;
      imageType = "qcow2";
    }
    ++ lib.optional (config.soph.microvm.varCacheStorage != 0) {
      image = "/persist/${config.networking.hostName}-varcache.qcow2";
      mountPoint = "/var/cache";
      size = config.soph.microvm.varCacheStorage;
      imageType = "qcow2";
    };
    fileSystems = {
      "/persist".neededForBoot = lib.mkForce true;
    }
    // (
      if (config.soph.microvm.varLibStorage != 0) then
        {
          "/var/lib".neededForBoot = lib.mkForce true;
        }
      else
        { }
    )
    // (
      if (config.soph.microvm.varCacheStorage != 0) then
        {
          "/var/cache".neededForBoot = lib.mkForce true;
        }
      else
        { }
    );
    services.openssh.hostKeys = [
      {
        path = "/persist/etc/ssh/ssh_host_ed25519_key";
        type = "ed25519";
      }
      {
        path = "/persist/etc/ssh/ssh_host_rsa_key";
        type = "rsa";
        bits = 4096;
      }
    ];

    networking = {
      useDHCP = false;
      interfaces.eth0 = {
        ipv6.addresses = [
          {
            address = config.soph.microvm.ip;
            prefixLength = 64;
          }
        ];
        ipv4.addresses = [
          {
            address = "10.51.128.${toString (150 + (config.microvm.vsock.cid or 0))}";
            prefixLength = 24;
          }
        ];
      };
      defaultGateway6 = {
        address = "fe80::6f4:1cff:febd:55bb";
        interface = "eth0";
      };
      defaultGateway = {
        address = "10.51.128.1";
        interface = "eth0";
      };
    };
    systemd.network.networks."40-eth0".networkConfig.IPv6AcceptRA = false;
    networking.nftables.enable = true;

    system.stateVersion = "26.05";
  };
}
