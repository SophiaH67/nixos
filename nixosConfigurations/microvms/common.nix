{
  config,
  lib,
  pkgs,
  ...
}:
{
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
  microvm.binScripts.tap-up = lib.mkAfter (
    lib.concatMapStringsSep "\n" (interface: ''
      ${lib.getExe' pkgs.iproute2 "ip"} link set dev '${interface.id}' master 'br0'
    '') (config.microvm.interfaces or [ ])
  );

  # -=-=-=- Login -=-=-=-
  services.openssh.enable = true;
  services.openssh.settings.PermitRootLogin = "yes";

  users.users.root = {
    hashedPassword = "$y$j9T$eOhLDBsaxbTWjecwf4JsB/$rC35fLav.QiMeutzGxQlvmDNYC5NiXXZBkqi15qAOG0";
    openssh.authorizedKeys.keyFiles = [ ../../secrets/id_ed25519_sk.pub ];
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
        address = "192.168.178.${toString (150 + (config.microvm.vsock.cid or 0))}";
        prefixLength = 24;
      }
    ];
  };
  networking.defaultGateway6 = {
    address = "fe80::62b5:8dff:fe35:2b08";
    interface = "eth0";
  };
  networking.defaultGateway = {
    address = "192.168.178.1";
    interface = "eth0";
  };

  # -=-=-=- Microvm.nix misc -=-=-=-
  microvm.hotplugMem = lib.mkDefault 2048;
}
