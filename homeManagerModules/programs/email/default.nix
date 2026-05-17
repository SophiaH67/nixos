{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophrams.email.enable = lib.mkEnableOption "Soph Email";

  config = lib.mkIf config.sophrams.email.enable {
    xdg = {
      enable = true;
      mimeApps.defaultApplications."x-scheme-handler/mailto" = "aerc.desktop";
    };

    home.packages = with pkgs; [
      w3m
      dante
    ];

    services.protonmail-bridge = {
      enable = true;
      extraPackages = with pkgs; [ gnome-keyring ];
    };

    programs.aerc = {
      enable = true;
      extraConfig = {
        general.unsafe-accounts-conf = true;

        filters = {
          "text/html" = "html | colorize";
          "text/plain" = "colorize";
          "text/calendar" = "calendar";
          "message/delivery-status" = "colorize";
          "message/rfc822" = "colorize";
          "image/*" = "${lib.getExe pkgs.kitty} +kitten icat -";
          "application/pdf" = "${pkgs.poppler-utils}/bin/pdftotext -nopgbrk -layout - -";
        };
      };
    };

    programs.thunderbird = {
      enable = true;
      profiles."Default" = {
        isDefault = true;
      };
    };

    accounts.email.accounts = rec {
      r1n4 = rec {
        address = "r1n4@r1n4.eu";
        realName = "R1n4";
        aliases = [
          "r1n4@mailbox.org"
          "soph@soph.zip"
        ];

        primary = true;
        aerc.enable = true;
        thunderbird.enable = true;
        gpg = {
          key = "CFCD 1655 F309 1EA9 9C78  C9DF 8808 DA6C 4B5E 1696";
          encryptByDefault = true;
          signByDefault = true;
        };
        folders.inbox = "INBOX";

        signature = {
          text = ''
            R1n4

            Web:    https://r1n4.eu
            Matrix: @r1n4:r1n4.eu
            PGP:    ed25519/0x8808DA6C4B5E1696
          '';
          showSignature = "append";
        };

        userName = "r1n4@mailbox.org";
        passwordCommand = "${pkgs.libsecret}/bin/secret-tool lookup email ${userName}";
        imap.host = "imap.mailbox.org";
        smtp.host = "smtp.mailbox.org";
      };

      sophia-roboco = rec {
        address = "sophia@roboco.dev";
        realName = "Sophia";
        aliases = [
          "sopa@fastmail.de"
          "sophia@fastmail.de"
        ];

        aerc.enable = true;
        gpg = {
          key = "9280 DCF1 D1F4 64F7 0E12  D050 1FB0 1D6A A110 6525";
          encryptByDefault = true;
          signByDefault = true;
        };
        folders.inbox = "INBOX";

        signature = {
          text = ''
            Sophia

            Matrix: @soph:soph.zip
            PGP:    ed25519/0x1FB01D6AA1106525
          '';
          showSignature = "append";
        };

        userName = "sophia@roboco.dev";
        passwordCommand = "${pkgs.libsecret}/bin/secret-tool lookup email ${userName}";
        imap.host = "imap.fastmail.com";
        smtp.host = "smtp.fastmail.com";
      };

      sophia-gay = rec {
        address = "sophia@sophiah.gay";
        inherit (sophia-roboco)
          realName
          gpg
          signature
          folders
          aerc
          ;

        imap = {
          host = "127.0.0.1";
          port = 1143;
          tls.enable = false;
        };
        smtp = {
          host = "127.0.0.1";
          port = 1025;
          tls.enable = false;
        };
        userName = "sophia@sophiah.gay";
        passwordCommand = "${pkgs.libsecret}/bin/secret-tool lookup email ${userName}";
      };
    };
  };
}
