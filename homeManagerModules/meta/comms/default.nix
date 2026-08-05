{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.soph.comms.enable = lib.mkEnableOption "Soph Comms";

  config = lib.mkIf config.soph.comms.enable {
    sophrams.email.enable = lib.mkDefault true;

    home.packages = with pkgs; [ dino ];

    xdg.configFile."goa-1.0/accounts.conf" = {
      force = true;
      text = ''
        [Account account_1770018240_0]
        Provider=webdav
        Identity=Soph
        PresentationIdentity=Soph@xn--wbrs17k.xn--55q89qy6p.com
        Uri=https://xn--wbrs17k.xn--55q89qy6p.com/remote.php/webdav
        CalendarEnabled=true
        CalDavUri=https://xn--wbrs17k.xn--55q89qy6p.com/remote.php/dav
        ContactsEnabled=true
        CardDavUri=https://xn--wbrs17k.xn--55q89qy6p.com/remote.php/dav
        FilesEnabled=true
        AcceptSslErrors=false

        [Account account_1784451317_0]
        Provider=imap_smtp
        Identity=r1n4@r1n4.eu
        PresentationIdentity=r1n4@r1n4.eu
        Enabled=true
        EmailAddress=r1n4@r1n4.eu
        Name=R1n4
        ImapHost=imap.mailbox.org
        ImapUserName=r1n4@mailbox.org
        ImapUseSsl=true
        ImapUseTls=false
        ImapAcceptSslErrors=false
        SmtpHost=smtp.mailbox.org
        SmtpUseAuth=true
        SmtpUserName=r1n4@mailbox.org
        SmtpAuthLogin=false
        SmtpAuthPlain=true
        SmtpUseSsl=true
        SmtpUseTls=false
        SmtpAcceptSslErrors=false
      '';
    };
  };
}
