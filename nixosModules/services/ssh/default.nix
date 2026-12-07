{
  config,
  lib,
  pkgs,
  self,
  ...
}:
{
  options.sophices.ssh.enable = lib.mkEnableOption "Soph Ssh";

  config = lib.mkIf config.sophices.ssh.enable {
    programs.ssh = {
      package = self.packages.${pkgs.stdenv.hostPlatform.system}.openssh-updated;
      pubkeyAcceptedKeyTypes = [
        "ssh-mldsa87-p384"
        "ssh-ed25519"
        "ssh-rsa"
      ];
    };
    networking.firewall.interfaces.isla0.allowedTCPPorts = lib.mkIf config.sophices.isla.enable [ 22 ];
    services.openssh = {
      enable = true;
      openFirewall = !(config.sophices.isla.enable or false);
      package = config.programs.ssh.package;
      hostKeys = lib.mkOverride 999 [
        {
          path = "${config.soph.base.secretLocation}/ssh/ssh_host_ed25519_key";
          type = "ed25519";
        }
        {
          path = "${config.soph.base.secretLocation}/ssh/ssh_host_mldsa87_p384_key";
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
