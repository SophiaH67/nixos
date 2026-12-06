{
  config,
  lib,
  pkgs,
  ...
}:
let
  openssh-updated = pkgs.openssh.overrideAttrs (prev: {
    src = pkgs.fetchFromGitHub {
      owner = "openssh";
      repo = "openssh-portable";
      rev = "0b7ebf7749a68badb2ef4f85ee7d645780d9ef2d";
      fetchSubmodules = false;
      hash = "sha256-MjNKISWBNtK32RvRz8M3FFmAZjBdPd1jxyOo9iFPk3Q=";
    };

    patches = lib.lists.filter (
      p:
      (toString p)
      != "/nix/store/yypdzaqxhlsk0xd42p7rib6vnm6szddd-openssh-auth-passwd-include-stdlib.patch"
    ) prev.patches;
  });
in
{
  options.sophices.ssh.enable = lib.mkEnableOption "Soph Ssh";

  config = lib.mkIf config.sophices.ssh.enable {
    programs.ssh = {
      package = openssh-updated;
      pubkeyAcceptedKeyTypes = [
        "ssh-mldsa87-p384"
        "ssh-ed25519"
        "ssh-rsa"
      ];
    };
    services.openssh = {
      enable = true;
      package = openssh-updated;
      hostKeys = lib.mkOverride 999 [
        {
          path = "/etc/ssh/ssh_host_ed25519_key";
          type = "ed25519";
        }
        {
          path = "/etc/ssh/ssh_host_mldsa87_p384a_key";
          type = "mldsa87-p384";
        }
      ];
      settings = {
        X11Forwarding = true;
        PrintMotd = true;
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        AllowGroups = [
          "wheel"
          "sshable"
        ];
        PubkeyAcceptedAlgorithms = "ssh-ed25519,ssh-mldsa87-p384";
        Banner =
          let
            shortName = lib.toUpper (builtins.substring 0 3 config.networking.hostName);
          in
          "${pkgs.writeText "${shortName}-banner" ''
              ／l、
            （ﾟ､ ｡ ７
              l  ~ヽ
              じしf_,)ノ
              ---------
              [${shortName}]: Provide credentials
          ''}";
      };
      allowSFTP = true;
      #TODO: Set up a jail for failure to authenticate
    };

    services.fail2ban = {
      enable = true;
      maxretry = 10;

      bantime-increment = {
        enable = true;
      };
    };

    users.groups.sshable = { };
  };
}
