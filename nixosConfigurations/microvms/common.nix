{
  config,
  lib,
  pkgs,
  ...
}:
let
  # https://github.com/NixOS/nixpkgs/blob/9c6d827f8d4803d2880f052661fad342ebca9c0f/lib/trivial.nix#L1168-L1220
  toBaseDigits =
    base: i:
    let
      go =
        i:
        if i < base then
          [ i ]
        else
          let
            r = i - ((i / base) * base);
            q = (i - r) / base;
          in
          [ r ] ++ go q;
    in
    assert (base >= 2);
    assert (i >= 0);
    lib.reverseList (go i);

  toHexString =
    let
      hexDigits = {
        "10" = "A";
        "11" = "B";
        "12" = "C";
        "13" = "D";
        "14" = "E";
        "15" = "F";
      };
      toHexDigit = d: if d < 10 then toString d else hexDigits.${toString d};
    in
    i: lib.concatMapStrings toHexDigit (toBaseDigits 16 i);
in
{
  # -=-=-=- Networking -=-=-=-
  networking.usePredictableInterfaceNames = false;
  microvm.interfaces = [
    {
      type = "tap";
      id = "vm-${toString (config.microvm.vsock.cid or 0)}";
      mac = "02:00:00:00:00:${toHexString (config.microvm.vsock.cid or 0)}";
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
      image = "/persist/rina-persist.qcow2";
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

  networking.interfaces.eth0.ipv6.addresses = [
    {
      address = "2a02:810d:6f83:ad00:31c3:0::${toHexString (config.microvm.vsock.cid or 0)}";
      prefixLength = 64;
    }
  ];
  networking.defaultGateway6 = {
    address = "fe80::62b5:8dff:fe35:2b08";
    interface = "eth0";
  };
}
