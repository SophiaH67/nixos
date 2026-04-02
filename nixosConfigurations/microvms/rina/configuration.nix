{ lib, pkgs, ... }:
{
  networking.hostName = "r1n4";
  networking.domain = "eu";
  networking.usePredictableInterfaceNames = false;

  microvm.interfaces = [
    {
      type = "tap";
      id = "vm-a1";
      mac = "02:00:00:00:00:01";
      tap.vhost = true; # Enable vhost-net (~10 Gbps vs ~1.5 Gbps)
    }
  ];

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
      image = "/persist/rina-persist.qcow2";
      mountPoint = "/persist";
      size = 1024;
      imageType = "qcow2";
    }
  ];
  microvm.vsock.ssh.enable = true;
  microvm.vsock.cid = 14;
  microvm.binScripts.tap-up = lib.mkAfter ''
    ${lib.getExe' pkgs.iproute2 "ip"} link set dev 'vm-a1' master 'br0'
  '';

  users.users.root = {
    hashedPassword = "$y$j9T$eOhLDBsaxbTWjecwf4JsB/$rC35fLav.QiMeutzGxQlvmDNYC5NiXXZBkqi15qAOG0";
    openssh.authorizedKeys.keyFiles = [ ../../../secrets/id_ed25519_sk.pub ];
  };

  fileSystems."/persist".neededForBoot = lib.mkForce true;

  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "yes";
    hostKeys = [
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
  };

  networking.interfaces.eth0.ipv6.addresses = [
    {
      address = "2a02:810d:6f83:ad00:31c3:0::14";
      prefixLength = 64;
    }
  ];
  networking.defaultGateway6 = {
    address = "fe80::62b5:8dff:fe35:2b08";
    interface = "eth0";
  };
}
