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
  # TODO; add br0 interface to mococo and avoid this jank. Just don't want to
  # deal with that right now.
  options.soph.microvm.mococo = lib.mkOption {
    type = lib.types.bool;
    description = "Host is mococo?";
    default = false;
  };

  config = lib.mkIf config.soph.microvm.enable {
    # -=-=-=- Networking -=-=-=-
    networking.usePredictableInterfaceNames = false;
    microvm.interfaces = [
      {
        type = if config.soph.microvm.mococo then "macvtap" else "tap";

        id = "vm-${toString (config.microvm.vsock.cid or 0)}";
        mac = "02:00:00:00:00:${lib.strings.fixedWidthNumber 2 (config.microvm.vsock.cid or 0)}";

        macvtap.link = "eno1";
        macvtap.mode = "bridge";
        tap.vhost = true;
      }
    ];
    microvm.vsock.ssh.enable = true;
    microvm.vsock.cid = config.soph.microvm.cid;
    microvm.binScripts = lib.mkIf (!config.soph.microvm.mococo) {
      tap-up = lib.mkAfter (
        lib.concatMapStringsSep "\n" (interface: ''
          ${lib.getExe' pkgs.iproute2 "ip"} link set dev '${interface.id}' master 'br0'
        '') (config.microvm.interfaces or [ ])
      );
    };

    # -=-=-=- Login -=-=-=-
    services.openssh.enable = true;
    services.openssh.settings.PermitRootLogin = "yes";

    users.users.root = {
      hashedPassword = "$y$j9T$eOhLDBsaxbTWjecwf4JsB/$rC35fLav.QiMeutzGxQlvmDNYC5NiXXZBkqi15qAOG0";
      openssh.authorizedKeys.keyFiles = [ ../secrets/id_ed25519_sk.pub ];
    };

    # -=-=-=- Persistence -=-=-=-
    microvm.shares = [
      {
        source = "/nix/store";
        mountPoint = "/nix/.ro-store";
        tag = "ro-store";
        proto = "virtiofs";
      }
    ];
    microvm.volumes = [
      {
        image = "/persist/${config.networking.hostName}-persist.qcow2";
        mountPoint = "/persist";
        size = lib.mkDefault 1024;
        imageType = "qcow2";
      }
    ];
    fileSystems."/persist".neededForBoot = lib.mkForce true;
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

    networking.interfaces.eth0 = {
      ipv6.addresses = [
        {
          address = "2a02:810d:6f87:5980:31c3:0::${toString (config.microvm.vsock.cid or 0)}";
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
    networking.defaultGateway6 = {
      address = "fe80::62b5:8dff:fe35:2b08";
      interface = "eth0";
    };
    networking.defaultGateway = {
      address = "10.51.128.1";
      interface = "eth0";
    };

    # -=-=-=- Microvm.nix misc -=-=-=-
    microvm.hotplugMem = lib.mkDefault 2048;
  };
}
