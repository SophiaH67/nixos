{
  pkgs,
  config,
  lib,
  ...
}:
let
  garageNodes = {
    emir-zwei = "563e1ac825ee3323aa441e72c26d1030d6d4414aeb3dd25287c531e7fc2bc95d";
  };
  otherGarageNodeNames = builtins.filter (name: name != config.networking.hostName) (
    builtins.attrNames garageNodes
  );

  pruferWireguardKeys = {
    emir-zwei = "";
  };

  hostMap = builtins.listToAttrs (
    map (
      name:
      let
        hostHash = builtins.hashString "sha1" name;
        part1 = builtins.substring 0 4 hostHash;
        part2 = builtins.substring 4 4 hostHash;
        part3 = builtins.substring 8 4 hostHash;
        part4 = builtins.substring 12 4 hostHash;
      in
      {
        name = name;
        value = "fde5:3ac5:18a11:2fe3:${part1}:${part2}:${part3}:${part4}";
      }
    ) otherGarageNodeNames
  );
in
{
  imports = [ ../common.nix ];

  age.secrets = {
    garage_rpc_secret_file = {
      file = ../../../secrets/ex-machina-garage-rpc-secret.age;
      mode = "400";
    };
  };

  disko.devices.lvm_vg.memorybank.lvs.garage-metadata = {
    size = "16G";
    content = {
      type = "filesystem";
      format = "ext4";
      mountpoint = "/mnt/garage-metadata";
      mountOptions = [
        "defaults"
        "x-systemd.device-timeout=0"
      ];
    };
  };
  disko.devices.lvm_vg.memorybank.lvs.garage-data = {
    size = "64G";
    content = {
      type = "filesystem";
      format = "ext4";
      mountpoint = "/mnt/garage-data-memorybank";
      mountOptions = [
        "defaults"
        "x-systemd.device-timeout=0"
      ];
    };
  };

  networking.hosts = builtins.listToAttrs (
    map (entry: {
      name = entry.value;
      value = [ entry.name ];
    }) (lib.attrsToList hostMap)
  );

  networking.wireguard = {
    enable = true;
    interfaces = {
      em0prufer0 = {
        listenPort = 51867;
        mtu = 1500 - 80;
        generatePrivateKeyFile = true;
        privateKeyFile = "/var/lib/secrets/ex-machina-prufer.key";
        peers = map (name: {
          endpoint = "${name}.prufer.ex-machina.sophiah.gay";
          publicKey = pruferWireguardKeys.${name};
        }) otherGarageNodeNames;
      };
    };
  };

  services.garage = {
    enable = true;
    package = pkgs.garage_2;
    settings = {
      consistency_mode = "consistent";
      replication_factor = 3;

      metadata_dir = config.disko.devices.lvm_vg.memorybank.lvs.garage-metadata.content.mountpoint;
      data_dir = [
        {
          capacity = config.disko.devices.lvm_vg.memorybank.lvs.garage-data.size;
          path = config.disko.devices.lvm_vg.memorybank.lvs.garage-data.content.mountpoint;
        }
      ];
      block_size = "10MiB";
      rpc_bind_addr = "[::]:3901";
      bootstrap_peers = map (name: "${garageNodes.${name}}@${name}:3901") otherGarageNodeNames;
      allow_punycode = true;
      s3_api = {
        s3_region = "catnest";
        root_domain = "s3.ex-machina.sophiah.gay";
        advertise_endpoint = "https://s3.ex-machina.sophiah.gay";
      };
    };
  };
  systemd.services.garage.serviceConfig.LoadCredential =
    "rpc_secret_file:${config.age.secrets.garage_rpc_secret_file.path}";
  systemd.services.garage.environment.GARAGE_RPC_SECRET_FILE = "%d/rpc_secret_file";
  systemd.services.garage.environment.GARAGE_ALLOW_WORLD_READABLE_SECRETS = "true"; # it's not world-readable, but ig they don't know about systemd credentials
  systemd.services.garage.serviceConfig.Group = "garage";
  systemd.services.garage.serviceConfig.User = "garage";
  systemd.services.garage.serviceConfig.DynamicUser = false;
  networking.domain = "prufer.ex-machina.sophiah.gay";

  users.groups.garage = { };
  users.users.garage = {
    isSystemUser = true;
    group = "garage";
  };
}
