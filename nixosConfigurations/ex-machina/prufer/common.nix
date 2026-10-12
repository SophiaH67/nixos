{
  pkgs,
  config,
  lib,
  ...
}:
let
  garageNodes = {
    emir-zwei = "7bd15a2e18332fc925b8ea53c15eedef7692492447d144e5c644c43d21f568c1";
    emir-drei = "5da2f95bd0cab5fa9156a3b7d445ab4d7be5e27f8486aa02073e4a6349963141";
    emir-vier = "ea689e64912975bcb90b686316298a632c08ad7dd8f410ee03b4e64b3366ca16";
  };
  otherGarageNodeNames = builtins.filter (name: name != config.networking.hostName) (
    builtins.attrNames garageNodes
  );

  pruferWireguardKeys = {
    emir-zwei = "DyEA387XCsQnE8tyzLq2sCb5D7VNDpKQWT/yqvQMzgY=";
    emir-drei = "j5mo6RB0g/4ZgXanARo0fCiCqBeupLHaoDZDd5NVgE0=";
    emir-vier = "qU3B/+7ThnDsJpNIPDCkhIXl3XgZO/3fZDOfKS3jdRI=";
  };

  pruferIps = {
    emir-zwei = "2a02:810d:6f87:5980:e251:d8ff:fe1d:cd1e";
    emir-drei = "2a02:810d:6f87:5980:beee:7bff:fe09:de16";
    emir-vier = "2a02:810d:6f87:5980:4216:7eff:fee6:f5a";
  };

  wireguardHostMap = builtins.listToAttrs (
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
        value = "fde8:3ac5:18a1:2fe3:${part1}:${part2}:${part3}:${part4}";
      }
    ) (builtins.attrNames garageNodes)
  );
in
{
  imports = [
    ../common.nix
    ./common-gateway.nix
  ];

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
      mountpoint = "/var/lib/garage/metadata";
      mountOptions = [
        "defaults"
        "x-systemd.device-timeout=0"
      ];
    };
  };
  disko.devices.lvm_vg.memorybank.lvs.garage-data = {
    size = lib.mkDefault "64G";
    content = {
      type = "filesystem";
      format = "ext4";
      mountpoint = "/var/lib/garage/data-memorybank";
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
    }) (lib.attrsToList wireguardHostMap)
  );

  networking.firewall.interfaces = {
    ${config.soph.ex-machina.primaryInterface}.allowedUDPPorts = [
      config.networking.wireguard.interfaces.em0prufer0.listenPort
    ];
    em0prufer0.allowedTCPPorts = [
      3901
    ];
  };
  networking.wireguard = {
    enable = true;
    interfaces = {
      em0prufer0 = rec {
        listenPort = 51867;
        mtu = 1500 - 80;
        generatePrivateKeyFile = true;
        ips = [
          "${wireguardHostMap.${config.networking.hostName}}/128"
        ];
        privateKeyFile = "/persist/secrets/wireguard/ex-machina-prufer.key";
        peers = map (name: {
          name = name;
          endpoint = "[${pruferIps.${name}}]:${toString listenPort}";
          allowedIPs = [
            "${wireguardHostMap.${name}}/128"
          ];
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
      rpc_bind_addr = "[${wireguardHostMap.${config.networking.hostName}}]:3901";
      bootstrap_peers = map (name: "${garageNodes.${name}}@${name}:3901") otherGarageNodeNames;
      allow_punycode = true;
      s3_api = {
        s3_region = "catnest";
        root_domain = "s3.ex-machina.sophiah.gay";
        advertise_endpoint = "https://s3.ex-machina.sophiah.gay";
        api_bind_addr = "[::1]:3900";
      };
    };
  };
  systemd.services.garage = {
    serviceConfig = {
      StateDirectory = "garage";
      LoadCredential = "rpc_secret_file:${config.age.secrets.garage_rpc_secret_file.path}";
      User = "garage";
      Group = "garage";
      DynamicUser = false;
    };
    environment = {
      GARAGE_RPC_SECRET_FILE = "%d/rpc_secret_file";
      GARAGE_ALLOW_WORLD_READABLE_SECRETS = "true"; # it's not world-readable, but ig they don't know about systemd credentials
    };
  };

  users.groups.garage = { };
  users.users.garage = {
    isSystemUser = true;
    group = "garage";
  };

  systemd.services.fix-garage-permissions = {
    description = "Fix permissions of garage state dir";
    after = config.systemd.services.garage.after;
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = "yes";
    };
    script = ''
      chown garage:garage /var/lib/garage
      chown garage:garage ${config.services.garage.settings.metadata_dir}
      ${lib.strings.join "\n" (
        map (data_dir: "chown garage:garage ${data_dir.path}") config.services.garage.settings.data_dir
      )}
    '';
    before = [ "garage.service" ];
  };
  networking.domain = "prufer.ex-machina.sophiah.gay";

  home-manager.users.sophia.programs.zsh.shellAliases.grg =
    "sudo garage --rpc-secret-file ${config.age.secrets.garage_rpc_secret_file.path} --rpc-host 5da2f95bd0cab5fa9156a3b7d445ab4d7be5e27f8486aa02073e4a6349963141@\\[${
      wireguardHostMap.${config.networking.hostName}
    }\\]:3901";
}
