{
  config,
  lib,
  ...
}:
{
  options.sophrams.chromium.enable = lib.mkEnableOption "Soph Chromium";

  config = lib.mkIf config.sophrams.chromium.enable {
    environment.variables = {
      BROWSER = "chromium";
    };

    programs.chromium = {
      enable = true;
      extraOpts = {
        "BrowserSignin" = 0;
        "SyncDisabled" = true;
        "PasswordManagerEnabled" = false;
        "SpellcheckEnabled" = true;
        ManagedBookmarks = [
          {
            toplevel_name = "Awruff wruff :3";
          }
          # Soph Stuff
          {
            name = "公民身份识别系统";
            url = "https://xn--15qt0w.xn--55q89qy6p.com/settings/apps";
          }
          {
            name = "源控";
            url = "https://xn--55q89qy6p.com/";
          }
          {
            name = "国内公民规划系统";
            url = "https://xn--wbrs17k.xn--55q89qy6p.com/";
          }
          # Misc
          {
            name = "Fedi";
            url = "https://fedi.soph.zip/main/friends";
          }
          {
            name = "Yuri";
            url = "https://twitter.com/";
          }
          {
            name = "Open Slopware";
            url = "https://codeberg.org/small-hack/open-slopware";
          }
          {
            name = "S-Bahn München Status";
            url = "https://bsky.app/profile/s-bahn-muenchen.de";
          }
          {
            name = "Fahrgastrechte";
            url = "https://int.bahn.de/en/buchung/fahrgastrechte?einstiegtyp=BC100";
          }
        ];
        BookmarkBarEnabled = true;

        # https://github.com/wimpysworld/nix-config/blob/92fcaeef7a87b608f7e041522d4627f31a8e6086/nixos/_mixins/desktop/apps/web-browsers/martin.nix#L35
        "HomePageLocation" = "https://kagi.com";
        "NewTabPageLocation" = "https://kagi.com";
      };
      defaultSearchProviderEnabled = true;
      defaultSearchProviderSuggestURL = "https://kagi.com/api/autosuggest?q={searchTerms}";
      defaultSearchProviderSearchURL = "https://kagi.com/search?q={searchTerms}";
    };
  };
}
