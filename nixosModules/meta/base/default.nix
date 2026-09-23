{
  config,
  lib,
  pkgs,
  inputs,
  self,
  ...
}:
let
  deviceKeys = import ../../../secrets/deviceKeys.nix;

  sshHostnames =
    let
      sshEnabled = builtins.filter (
        name:
        self.nixosConfigurations.${name}.config.services.openssh.enable
        && (builtins.hasAttr name deviceKeys)
      ) (builtins.attrNames self.nixosConfigurations);
    in
    map (name: name) sshEnabled;
in
{
  imports = [
    inputs.disko.nixosModules.disko
    inputs.nixos-generators.nixosModules.all-formats
  ];

  options.soph.base.enable = lib.mkEnableOption "Soph Nixos Base";
  options.soph.base.internet = lib.mkOption {
    default = true;
    type = lib.types.bool;
    description = "Soph Nixos Base";
  };

  config = lib.mkIf config.soph.base.enable {
    # -=-=- User -=-=-
    nix.settings.trusted-users = [ "@wheel" ];

    home-manager.extraSpecialArgs = {
      nixos-config = config;
    };

    home-manager.useGlobalPkgs = true;
    home-manager.backupFileExtension = "bak";
    home-manager.extraSpecialArgs = { inherit inputs; };
    home-manager.sharedModules = [
      ../../../homeManagerModules
      inputs.nixcord.homeModules.nixcord
      inputs.agenix.homeManagerModules.age
      inputs.nixvim.homeModules.nixvim
    ];
    home-manager.users.sophia = {
      soph.base.enable = true;
    };

    users.motd = "Hack for the sake of hacking!";

    users.users.sophia = {
      isNormalUser = true;
      description = "Sop";
      packages = [ pkgs.alacritty-graphics ]; # So servers accept my TERM= variable
      extraGroups = [
        "wheel"
        "dialout"
      ]
      ++ lib.optional config.networking.networkmanager.enable "networkmanager"
      ++ lib.optional config.virtualisation.docker.enable "docker"
      ++ lib.optional config.virtualisation.podman.enable "podman"
      ++ lib.optional config.virtualisation.libvirtd.enable "libvirtd";
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBjPFvYoD2YSwNJguumb6DJm4pLmQob257gSxgsrChaQ sophia@sophiah.gay"
        (builtins.readFile ../../../secrets/id_ed25519_sk.pub)
        (builtins.readFile ../../../secrets/t2.id_ed25519_sk.pub)
      ];
      shell = pkgs.zsh;
    };
    programs.zsh.enable = true;

    environment.variables = {
      EDITOR = "nvim";
      PAGER = "less";
      LESS = "--RAW-CONTROL-CHARS --mouse --wheel-lines=5 --use-color";
    };

    # -=-=- Boot -=-=-
    boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
    boot.loader.systemd-boot.enable = lib.mkDefault true;
    boot.loader.systemd-boot.configurationLimit = 35;

    # -=-=- Secrets -=-=-
    age.identityPaths = [
      "/etc/ssh/ssh_host_ed25519_key"
      "/persist/ssh/ssh_host_ed25519_key"
    ];

    # -=-=- Networking -=-=-
    networking.nftables.enable = true;
    networking.firewall.enable = true;
    networking.firewall.rejectPackets = true;
    networking.firewall.allowedTCPPorts = [ 22 ];
    networking.nameservers = lib.mkIf config.soph.base.internet [
      "::1"
      "1.1.1.1"
    ];
    networking.search = [
      "ex-machina.sophiah.gay"
      "dev.sophiah.gay"
    ];
    networking.resolvconf.enable = false;
    environment.etc."resolv.conf".text = lib.join "\n" (
      [ ]
      ++ lib.optional (config.networking.search != [ ]) "search ${lib.join " " config.networking.search}"
      ++ map (ns: "nameserver ${ns}") config.networking.nameservers
      ++ [ "options edns0 trust-ad" ]
    );
    networking.networkmanager.dns = lib.mkForce "none";
    services.resolved.enable = lib.mkForce false;
    services.unbound = {
      enable = config.soph.base.internet;
      settings = {
        server = {
          interface = [
            "::1"
          ];
          access-control = [ "::1/128 allow" ];
        };
      };
    };

    # -=-=- Security -=-=-
    systemd.tmpfiles.settings."10-nixos-directory"."/etc/nixos".d = {
      group = "wheel";
      mode = "0774";
    };

    security.sudo = {
      enable = true;
      wheelNeedsPassword = false;
    };

    sophices.ssh.enable = true;

    programs.ssh.knownHosts = builtins.listToAttrs (
      map (hostName: {
        name = hostName;
        value = {
          hostNames =
            let
              targetConfig = self.nixosConfigurations.${hostName}.config;
            in
            [ targetConfig.networking.hostName ]
            ++ lib.optional targetConfig.sophices.isla.enable "${hostName}.isla"
            ++ lib.optional (targetConfig.networking.domain != null) targetConfig.networking.fqdn;
          publicKey = deviceKeys.${hostName};
        };
      }) sshHostnames
    );

    # boot.kernelParams = [
    #   "kernel.kexec_load_disabled=1"
    # ];

    environment.systemPackages = with pkgs; [
      # START: https://archlinux.org/packages/core/any/base/
      coreutils-full
      file
      findutils
      gawk
      gnugrep
      gnused
      iproute2
      iputils
      pciutils
      psmisc
      # END: https://archlinux.org/packages/core/any/base/
      tree
      sbctl
      usbutils
      binutils
      rsync-good
      waypipe
    ];
    environment.defaultPackages = lib.mkForce [ ];

    # -=-=- Locale -=-=-
    console.keyMap = "us";
    time.timeZone = "Europe/Berlin";
    i18n.defaultLocale = "en_GB.UTF-8";
    i18n.extraLocaleSettings = {
      LC_ADDRESS = "de_DE.UTF-8";
      LC_IDENTIFICATION = "de_DE.UTF-8";
      LC_MEASUREMENT = "de_DE.UTF-8";
      LC_MONETARY = "de_DE.UTF-8";
      LC_NAME = "de_DE.UTF-8";
      LC_NUMERIC = "de_DE.UTF-8";
      LC_PAPER = "de_DE.UTF-8";
      LC_TELEPHONE = "de_DE.UTF-8";
      LC_TIME = "de_DE.UTF-8";
      LANGUAGE = "en_GB.UTF-8";
    };

    # -=-=- Nix -=-=-
    nixpkgs.overlays =
      let
        pkgs-stable = import inputs.nixpkgs-stable {
          system = pkgs.stdenv.hostPlatform.system;
        };
      in
      [
        (final: prev: {
          feather = pkgs-stable.feather;
        })
      ];
    soph.deslop.enable = true;
    virtualisation.vmVariant = {
      virtualisation.tpm.enable = true;
      virtualisation.memorySize = 3072;
    };

    nixpkgs.config.allowUnfree = true;
    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      min-free = 100 * 1024 * 1024; # 100gb
      max-free = 200 * 1024 * 1024; # 200gb

      max-jobs = 2; # Only 2 jobs at the same time
      cores = 0; # But use all available cores

      substituters = lib.mkForce [
        "https://cache.nixos.org/"
        "https://nix-community.cachix.org"
      ];
      trusted-public-keys = lib.mkForce [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
      fallback = true; # For when caches are borked

      extra-sandbox-paths = [ "/var/cache/ccache" ];
    };
    systemd.tmpfiles.settings = {
      "10-ccache"."/var/cache/ccache".d = {
        user = "root";
        group = "nixbld";
        mode = "0770";
      };
    };
    nix.optimise.automatic = false;
    nix.gc.automatic = false;
    nix.package = pkgs.lixPackageSets.stable.lix;
    system.stateVersion = "25.05"; # Did you read the comment?
  };
}
