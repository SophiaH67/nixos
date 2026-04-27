{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophrams.keepassxc.enable = lib.mkEnableOption "Soph Keepassxc";

  config = lib.mkIf config.sophrams.keepassxc.enable {
    programs.keepassxc = {
      enable = true;
    };

    services.syncthing.settings.folders."/home/sophia/KeePassXC" = {
      id = "0k33p-2ssxc";
      devices = [
        "ayumu"
        "rikka"
        "Yukihana Lamy"
      ];
      label = "Keepass XC";
    };

    home.packages = [
      (pkgs.writeScriptBin "soph-update-credentials" ''
        printf "Database Password: "
        read -s KEEPASS_PASS

        echo $KEEPASS_PASS | ${pkgs.lib.getExe' pkgs.keepassxc "keepassxc-cli"} show ~/KeePassXC/Sophwords.kdbx -a password Mailbox | ${pkgs.lib.getExe' pkgs.libsecret "secret-tool"} store --label 'Email: r1n4@mailbox.org' email r1n4@mailbox.org
        echo $KEEPASS_PASS | ${pkgs.lib.getExe' pkgs.keepassxc "keepassxc-cli"} show ~/KeePassXC/Sophwords.kdbx -a password "NixOS/Fastmail AppCredential" | ${pkgs.lib.getExe' pkgs.libsecret "secret-tool"} store --label 'Email: sophia@roboco.dev' email sophia@roboco.dev

        unset KEEPASS_PASS
        echo "Done!"
      '')
    ];
  };
}
