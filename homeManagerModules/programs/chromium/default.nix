{
  config,
  lib,
  pkgs,
  nixos-config,
  ...
}:
{
  options.sophrams.chromium.enable = lib.mkOption {
    type = lib.types.bool;
    default = nixos-config.sophrams.chromium.enable;
    description = "Soph Chromium";
  };

  config = lib.mkIf config.sophrams.chromium.enable {
    programs.chromium = {
      enable = true;
      package = (
        pkgs.chromium.override {
          enableWideVine = true;
          commandLineArgs = [
            "--disable-features=ExtensionManifestV2Unsupported,ExtensionManifestV2Disabled"
          ];
        }
      );
      dictionaries = with pkgs.hunspellDictsChromium; [
        de_DE
        en_GB
      ];
      extensions = [
        { id = "cjpalhdlnbpafiamejdnhcphjbkeiagm"; } # Ublock origin
        { id = "gppongmhjkpfnbhagpmjfkannfbllamg"; } # wappalyzer
        { id = "hlepfoohegkhhmjieoechaddaejaokhf"; } # refined github
        { id = "dbepggeogbaibhgnhhndojpepiihcmeb"; } # vimium
        { id = "gcknhkkoolaabfmlnjonogaaifnjlfnp"; } # FoxyProxy
        { id = "eninkmbmgkpkcelmohdlgldafpkfpnaf"; } # Reddit Untranslate
        { id = "mpiodijhokgodhhofbcjdecpffjipkle"; } # SingleFile
        { id = "jghecgabfgfdldnmbfkhmffcabddioke"; } # Volume Master
        { id = "cdglnehniifkbagbbombnjghhcihifij"; } # Kagi Extension
        { id = "alblebhaoakdgapamjdifdfnaicpnklm"; } # Kagi Translate
      ];
    };
  };
}
