{
  config,
  lib,
  ...
}:
{

  options.soph.system-email.enable = lib.mkEnableOption "Soph System Email";

  config = lib.mkIf config.soph.system-email.enable {
    age.secrets."system-email-msmtprc" = {
      file = ../../../secrets/system-email-msmtprc.age;
      mode = "444";
    };

    programs.msmtp = {
      enable = true;
    };

    environment.etc."msmtprc" = lib.mkForce {
      source = config.age.secrets."system-email-msmtprc".path;
    };
  };
}
