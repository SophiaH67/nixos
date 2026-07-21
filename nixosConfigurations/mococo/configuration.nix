{
  lib,
  pkgs,
  self,
  inputs,
  ...
}:
{
  imports = [
    ./backup.nix
    ./containers
  ];

  nixpkgs.overlays = [
    (final: prev: {
      redis = inputs.nixpkgs-master.legacyPackages.x86_64-linux.redis;
      matrix-synapse-unwrapped = prev.matrix-synapse-unwrapped.overrideAttrs (prevAttrs: {
        patches = (prevAttrs.patches or [ ]) ++ [
          (pkgs.fetchpatch {
            url = "https://patch-diff.githubusercontent.com/raw/element-hq/synapse/pull/19723.patch";
            hash = "sha256-p9IMyatYOn4BiccUTD8YFEUfz5Tx9NpsU6g8wKRkqRU=";
          })
        ];
      });
    })
  ];

  soph.base.enable = true;
  sophices.builder.enable = true;

  # https://grahamc.com/blog/erase-your-darlings/
  boot.initrd.postDeviceCommands = lib.mkAfter ''
    zfs rollback -r Fuwawa/local/root@blank
  '';

  networking.hostName = "mococo";
  networking.domain = "dev.sophiah.gay";

  users.mutableUsers = false; # Everything gets thrown out on reboot anyway
  home-manager.users.sophia = {
    sophrams.atuin.enable = lib.mkForce false;
  };

  services.zfs.autoScrub.enable = true;
  services.zfs.autoSnapshot.enable = true;
  services.zfs.trim.enable = true;

  sophices.boot-unlock.enable = true;

  services.openssh.hostKeys = [
    {
      path = "/persist/ssh/ssh_host_ed25519_key";
      type = "ed25519";
    }
    {
      path = "/persist/ssh/ssh_host_rsa_key";
      type = "rsa";
      bits = 4096;
    }
  ];

  networking.nftables.enable = true;

  sophices.docker.enable = true;
  virtualisation.docker.daemon.settings.data-root = lib.mkForce "/persist/docker";
  hardware.graphics.enable32Bit = true;

  networking.firewall = {
    allowedTCPPorts = [
      80
      443
      8123

      # Mc
      25564
      25565
      25510
      25511

      # Plex
      32400

      # Syncthing
      59500

      # Unifi
      5671
      8443
      8080
      6789
    ];
    allowedUDPPorts = [
      34197 # Factorio
      59500

      # Unifi
      1900
      3478
      5514
      10001
      10101
    ];
  };

  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  networking.nat = {
    enable = true;
    internalInterfaces = [
      "ve-*"
      "ve-+"
    ];
    externalInterface = "br0";
    enableIPv6 = true;
  };

  # Remove "127.0.0.2 mococo.dev.sophiah.gay mococo", which caused a lot of issues in docker
  networking.hosts = lib.mkForce {
    "127.0.0.1" = [ "localhost" ];
    "::1" = [ "localhost" ];
  };

  services.snowflake-proxy.enable = true;

  services.matrix-tuwunel = {
    enable = false;
    settings = {
      global = {
        max_request_size = 1024 * 1024 * 1024; # 1 GiB
        server_name = "cat.sophiah.gay";
        new_user_displayname_suffix = "🩷";
        log = "debug";
        trusted_servers = [ "matrix.org" ];
        unix_socket_path = "/run/tuwunel/tuwunel.sock";
      };
    };
  };

  # systemd.services.matrix-synapse.requires = [ "docker.service" ];
  services.matrix-synapse = {
    enable = true;
    configurePostgres = true;
    configureRedisLocally = true;
    enableRegistrationScript = false;
    domain = "soph.zip";
    settings = {
      server_name = "soph.zip";
      listeners = [
        {
          path = "/run/matrix-synapse/matrix-synapse.sock";
          resources = [
            {
              names = [
                "client"
                "federation"
              ];
              compress = false;
            }
          ];
        }
      ];
      oidc_providers = [
        {
          idp_id = "taiwan_auth_system";
          idp_name = "公民身份识别系统";
          issuer = "https://xn--15qt0w.xn--55q89qy6p.com";
          client_id = "82c5ed76-36b0-42b2-8458-75cefcd55e72";
          # Marked as public client, should be fine
          client_secret = "nMiOY8BatrgvkvNubKsypnjXPdBzXNOz";
          pkce_method = "always";
          scopes = [
            "openid"
            "profile"
            "email"
          ];
          authorization_endpoint = "https://xn--15qt0w.xn--55q89qy6p.com/authorize";
          token_endpoint = "https://xn--15qt0w.xn--55q89qy6p.com/api/oidc/token";
          userinfo_endpoint = "https://xn--15qt0w.xn--55q89qy6p.com/api/oidc/userinfo";

          user_mapping_provider.config = {
            localpart_template = "{{ user.preferred_username }}";
            display_name_template = "{{ user.display_name }}";
            email_template = "{{ user.email }}";
          };
        }
      ];
    };
  };

  networking.tempAddresses = "disabled";

  environment.etc.cinny.source = pkgs.cinny-unwrapped;
  environment.etc."cinny/config.json".source = ./cinny-config.json;

  virtualisation.libvirtd.enable = false;
  virtualisation.spiceUSBRedirection.enable = true;

  soph.system-email.enable = true;

  networking.firewall.extraInputRules = lib.strings.join "" (
    map (addr: ''
      ip6 saddr ${addr.address} tcp dport 26430 accept
    '') self.nixosConfigurations.microvm-public-ingress.config.networking.interfaces.eth0.ipv6.addresses
  );

  networking.bridges = {
    br0 = {
      interfaces = [ "eno1" ];
    };
  };
  networking = {
    interfaces.br0 = {
      ipv6.addresses = [
        {
          address = "2a02:810d:6f87:5980:1ac0:4dff:fed9:df52";
          prefixLength = 64;
        }
      ];
      ipv4.addresses = [
        {
          address = "10.51.128.5";
          prefixLength = 24;
        }
      ];
    };
    defaultGateway6 = {
      address = "fe80::6f4:1cff:febd:55bb";
      interface = "br0";
    };
    defaultGateway = {
      address = "10.51.128.1";
      interface = "br0";
    };
  };

  microvm.vms = {
    microvm-roboco = {
      evaluatedConfig = self.nixosConfigurations.microvm-roboco;
      restartIfChanged = true;
    };

    microvm-stats-soph-zip = {
      evaluatedConfig = self.nixosConfigurations.microvm-stats-soph-zip;
      restartIfChanged = true;
    };

    microvm-xn--55q89qy6p-com = {
      evaluatedConfig = self.nixosConfigurations.microvm-xn--55q89qy6p-com;
      restartIfChanged = true;
    };
  };

  sophices.tor = {
    enable = true;
    enableIslaRelay = true;
  };

  services.openthread-border-router = {
    enable = true;
    radio = {
      device = "/dev/serial/by-id/usb-dresden_elektronik_Thread_RCP__ConBee_II__DE2706725-if00";
      baudRate = 115200;
      flowControl = true;
    };
    web.enable = false;
    rest.listenAddress = "::";
    backboneInterfaces = [ "br0" ];
  };

  environment.systemPackages = [
    pkgs.nvtopPackages.nvidia
  ];
}
