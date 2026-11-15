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
          isDefault = true;
          containersForce = true;

          settings = {
            "browser.sessionstore.newTabOnRestore" = true;
            "browser.startup.page" = 3;
            "devtools.everOpened" = true;
            "privacy.fingerprintingProtection" = true;
          };

          containers = {
            personal = {
              id = 2;
              name = "Personal";
              color = "blue";
              icon = "fingerprint";
            };
            travel = {
              id = 7;
              name = "Travel";
              color = "turquoise";
              icon = "vacation";
            };
            shopping = {
              id = 3;
              name = "Shopping";
              color = "yellow";
              icon = "cart";
            };
            mrow = {
              id = 5;
              name = "Mrow";
              color = "pink";
              icon = "pet";
            };

            # Site-specific
            aliexpress = {
              id = 4;
              name = "Aliexpress";
              color = "orange";
              icon = "cart";
            };
            kagi = {
              id = 6;
              name = "Kagi";
              color = "yellow";
              icon = "circle";
            };
          };
          containerSiteAssociations = {
            "aliexpress.com" = 4;
            "nl.aliexpress.com" = 4;
            "de.aliexpress.com" = 4;
            "kagi.com" = 6;
            "www.bahn.de" = 7;
            "www.ns.nl" = 7;
            "www.intercity.pl" = 7;
            "www.interrail.com" = 7;
          };

          extensions = {
            force = true;
            packages = with extensions; [
              ublock-origin
              kagi-search
              vimium
              ctrl-number-to-switch-tabs
              container-proxy
            ];
            settings = {
              "contaner-proxy@bekh-ivanov.me".settings = {
                proxies = [
                  {
                    doNotProxyLocal = true;
                    host = "::1";
                    id = "4cd3c605-8b43-4160-9010-739aea12d1a9";
                    password = "";
                    port = 9150;
                    proxyDNS = true;
                    title = "Tor :3";
                    type = "socks";
                    username = "";
                  }
                ];
                relations = {
                  firefox-default = [ "4cd3c605-8b43-4160-9010-739aea12d1a9" ];
                  firefox-container-2 = [ "4cd3c605-8b43-4160-9010-739aea12d1a9" ];
                  firefox-container-3 = [ "4cd3c605-8b43-4160-9010-739aea12d1a9" ];
                  firefox-container-5 = [ "4cd3c605-8b43-4160-9010-739aea12d1a9" ];
                };
              };

              "uBlock0@raymondhill.net" = {
                force = true;
                settings = rec {
                  selectedFilterLists = [
                    "ublock-filters"
                    "ublock-badware"
                    "ublock-privacy"
                    "ublock-unbreak"
                    "ublock-quick-fixes"
                  ]
                  ++ importedLists;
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
