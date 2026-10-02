{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  options.sophrams.librewolf.enable = lib.mkEnableOption "Soph Librewolf";

  config = lib.mkIf config.sophrams.librewolf.enable {
    programs.librewolf =
      let
        extensions = inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system};
      in
      {
        enable = true;
        profiles.r1n4 = {
          extensions = {
            force = true;
            packages = with extensions; [
              ublock-origin
              kagi-search
            ];
            settings."uBlock0@raymondhill.net" = {
              force = true;
              settings = {
                selectedFilterLists = [
                  "ublock-filters"
                  "ublock-badware"
                  "ublock-privacy"
                  "ublock-unbreak"
                  "ublock-quick-fixes"
                  "https://raw.githubusercontent.com/Stevoisiak/Stevos-AI-Blocklist/refs/heads/main/GenAI-Blocklist.txt"
                ];
                userSettings = rec {
                  importedLists = [
                    "https://raw.githubusercontent.com/Stevoisiak/Stevos-AI-Blocklist/refs/heads/main/GenAI-Blocklist.txt"
                  ];
                  externalLists = lib.concatStringsSep "\n" importedLists;
                  cloudStorageEnabled = false;
                };
              };
            };
          };

          search = {
            force = true;
            default = "Kagi";

            engines."Kagi" = {
              updateInterval = 24 * 60 * 60 * 1000;
              definedAliases = [ "@kagi" ];
              urls = [
                {
                  template = "https://kagi.com/search";
                  params = [
                    {
                      name = "q";
                      value = "{searchTerms}";
                    }
                  ];
                }
              ];
            };
          };
        };
      };
  };
}
