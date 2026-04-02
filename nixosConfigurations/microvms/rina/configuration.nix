{ lib, pkgs, ... }:
{
  networking.hostName = "r1n4";
  networking.domain = "eu";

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
  microvm.vsock.cid = 67;

  users.users.r1n4 = {
    isNormalUser = true;
    expires = "2026-04-04";
    openssh.authorizedKeys.keyFiles = [ ../../../secrets/id_ed25519_sk.pub ];
    password = "password";
    extraGroups = [ "wheel" ];
    packages = [ pkgs.dhcpcd ];
  };
  networking.networkmanager.enable = true;
  security.sudo = {
    execWheelOnly = true;
    wheelNeedsPassword = false;
  };
  fileSystems."/persist".neededForBoot = lib.mkForce true;

  services.openssh = {
    enable = true;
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

}
