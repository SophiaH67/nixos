{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophices.ssh.enable = lib.mkEnableOption "Soph Ssh";

  config = lib.mkIf config.sophices.ssh.enable {
    services.openssh = {
      enable = true;
      # Default only ed25519
      hostKeys = lib.mkOverride 999 [
        {
          path = "/etc/ssh/ssh_host_ed25519_key";
          type = "ed25519";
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
