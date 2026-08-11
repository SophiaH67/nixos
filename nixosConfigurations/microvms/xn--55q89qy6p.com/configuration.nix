{ pkgs, lib, ... }:
{
  networking.hostName = "xn--55q89qy6p";
  networking.domain = "com";

  microvm.mem = 8192;
  microvm.vcpu = 4;

  networking.firewall.allowedTCPPorts = [ 22 ];
  environment.systemPackages = [ pkgs.lsof ];

  services.openssh.ports = [ 23 ];
  soph.microvm = {
    enable = true;
    cid = 21;
    storage = 8192;
    varLibStorage = 16 * 1024;
    varCacheStorage = 32 * 1024;
    ip = "2a02:810d:6f87:5980::b0c1";

    nginx = {
      enable = true;
      iocaine.enable = false; # first without, then later turn it on for stats reasons
      virtualHosts = {
        "xn--55q89qy6p.com" = {
          locations = {
            "/" = {
              proxyPass = "http://127.0.0.1:3000";
            };
          };
        };
      };
    };
  };

  nixpkgs.overlays = [
    (final: prev: {
      renovate = prev.renovate.overrideAttrs (old: {
        fixupPhase = ''
          ${old.fixupPhase or ""}
          cp ${./utils.js} $out/lib/node_modules/renovate/node_modules/.pnpm/adm-zip@0.5.17/node_modules/adm-zip/util/utils.js
        '';
      });
    })
  ];

  sophices.docker.enable = true;
  virtualisation.docker.daemon.settings.data-root = lib.mkForce "/persist/docker";

  systemd.services.docker-compose-up = {
    description = "Run docker compose up with a compose file";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = pkgs.writeShellScript "docker-compose-up" ''
        ${lib.getExe pkgs.docker-compose} -f ${./docker-compose.yml} pull
        ${lib.getExe pkgs.docker-compose} -f ${./docker-compose.yml} up -d
      '';
      RemainAfterExit = "yes";
    };
    wantedBy = [ "multi-user.target" ];
  };

  sophices.renovate.enable = true;

  microvm.shares = [
    {
      source = "/Fuwawa/appdata/gitea";
      mountPoint = "/Fuwawa/appdata/gitea";
      tag = "appdata-gitea";
      proto = "virtiofs";
    }
  ];

  fileSystems."/tmp" = {
    device = "/var/cache";
    fsType = "none";
    options = [ "bind" ];
  };
}
