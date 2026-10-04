{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophrams.keepassxc.enable = lib.mkEnableOption "Soph Keepassxc";

  config = lib.mkIf config.sophrams.keepassxc.enable {
    services.syncthing.settings.folders."/home/sophia/KeePassXC" = {
      id = "0k33p-2ssxc";
      devices = [
        "ayumu"
        "rikka"
        "Yukihana Lamy"
        "mococo"
      ];
      label = "Keepass XC";
    };

    dconf.settings = {
      "org/gnome/World/Secrets" = {
        clear-clipboard = 10;
        generator-use-numbers = true;
        generator-use-symbols = true;
        generator-words = 6;
        last-opened-database = "file:///home/sophia/KeePassXC/Sophwords.kdbx";
        last-opened-list = [ "file:///home/sophia/KeePassXC/Sophwords.kdbx" ];
        remember-composite-key = false;
        save-automatically = false;
        database-lock-timeout = 30;
      };
    };

    home.packages = with pkgs; [
      (gnome-secrets.overrideAttrs (
        final: prev: {
          patches = (prev.patches or [ ]) ++ [ ./change-gnome-secret-shortcuts-to-match-keepassxc.patch ];
        }
      ))
      chipass
      (writeScriptBin "soph-update-credentials" ''
        printf "Database Password: "
        read -s KEEPASS_PASS

        echo $KEEPASS_PASS | ${lib.getExe' chipass "ChiPass-cli"} show ~/KeePassXC/Sophwords.kdbx -a password Mailbox | ${lib.getExe' libsecret "secret-tool"} store --label 'Email: r1n4@mailbox.org' email r1n4@mailbox.org
        echo $KEEPASS_PASS | ${lib.getExe' chipass "ChiPass-cli"} show ~/KeePassXC/Sophwords.kdbx -a password "NixOS/Fastmail AppCredential" | ${lib.getExe' libsecret "secret-tool"} store --label 'Email: sophia@roboco.dev' email sophia@roboco.dev

        unset KEEPASS_PASS
        echo "Done!"
      '')
    ];
  };
}
