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
        pkgs.ungoogled-chromium.override {
          enableWideVine = true;
        }
      );
      commandLineArgs = [
        "--disable-features=ExtensionManifestV2Unsupported,ExtensionManifestV2Disabled"
      ];
      dictionaries = with pkgs.hunspellDictsChromium; [
        de_DE
        en_GB
      ];
      # https://github.com/nix-community/home-manager/issues/2216#issuecomment-917507881
      extensions =
        let
          createChromiumExtensionFor =
            browserVersion:
            {
              id,
              sha256,
              version,
            }:
            {
              inherit id version;

              crxPath = builtins.fetchurl {
                url = "https://clients2.google.com/service/update2/crx?response=redirect&acceptformat=crx2,crx3&prodversion=${browserVersion}&x=id%3D${id}%26installsource%3Dondemand%26uc";
                name = "${id}.crx";
                inherit sha256;
              };
            };
          createChromiumExtension = createChromiumExtensionFor (
            lib.versions.major config.programs.chromium.package.version
          );
        in
        [
          # Ublock origin
          (createChromiumExtension {
            id = "cjpalhdlnbpafiamejdnhcphjbkeiagm";
            sha256 = "sha256-VJ1fsew67rnYSg2Z8pqUlMtqYKjNA8Lmk6s5vqMyPBw=";
            version = "1.71.0";
          })
          # wappalyzer
          (createChromiumExtension {
            id = "gppongmhjkpfnbhagpmjfkannfbllamg";
            sha256 = "sha256-W/My6axUfnti/DVJPPqapRqSTcc2RPXb+mOHgFfHZT0=";
            version = "6.12.2";
          })
          # refined github
          (createChromiumExtension {
            id = "hlepfoohegkhhmjieoechaddaejaokhf";
            sha256 = "sha256-X5b2m36PksOBzCtFNGOQ2YEY1axap+ggRtAhJ56xkJc=";
            version = "26.5.24";
          })
          # vimium
          (createChromiumExtension {
            id = "dbepggeogbaibhgnhhndojpepiihcmeb";
            sha256 = "sha256-MZjCaqcZvkYt6lhQUPvtm4uAYo1X6oihE7q/UzTFUXw=";
            version = "2.4.2";
          })
          # FoxyProxy
          (createChromiumExtension {
            id = "gcknhkkoolaabfmlnjonogaaifnjlfnp";
            sha256 = "sha256-B0LnrmxNQ3B1iKk89jaIC6Q0k3IP3YEW6yJnW+n4sG4=";
            version = "9.2";
          })
          # Reddit Untranslate
          (createChromiumExtension {
            id = "eninkmbmgkpkcelmohdlgldafpkfpnaf";
            sha256 = "sha256-eo4oYvSVBQi2P9St2eMFK3toJNS9uqW3JJ3+BWxAuZc=";
            version = "2.2.0";
          })
          # SingleFile
          (createChromiumExtension {
            id = "mpiodijhokgodhhofbcjdecpffjipkle";
            sha256 = "sha256-C9cLguufxQbY4QbQOA6KDC2oeXMPP+gUOdK1qc1sD0E=";
            version = "1.22.98";
          })
          # Kagi Extension
          (createChromiumExtension {
            id = "cdglnehniifkbagbbombnjghhcihifij";
            sha256 = "sha256-weiUUUiZeeIlz/k/d9VDSKNwcQtmAahwSIHt7Frwh7E=";
            version = "1.2.2.5";
          })
          # Kagi Translate
          (createChromiumExtension {
            id = "alblebhaoakdgapamjdifdfnaicpnklm";
            sha256 = "sha256-D4p5GDZFFIRrbhCT6g7Gu+4c2qaQJzI7jG4Z0FoFyK0=";
            version = "0.1.8";
          })
          # Noscript
          (createChromiumExtension {
            id = "doojmbjmlfjjnbmnoijecmcbfeoakpjm";
            sha256 = "sha256-x+hP/iCoVv8LdqO2o+mFNWNPzHcQsZXURNgxh9gUxMs=";
            version = "13.6.18";
          })
          # User-Agent Switcher and Manager
          (createChromiumExtension {
            id = "bhchdcejhohfmigjafbampogmaanbfkg";
            sha256 = "sha256-oKSxB1tJLYHWOEvRFq9+apmWkQ+dZGsng31q/RNoUIg=";
            version = "0.6.7";
          })
          # Shinigami Eyes
          (createChromiumExtension {
            id = "ijcpiojgefnkmcadacmacogglhjdjphj";
            sha256 = "sha256-/Bz+SpCNM5gEMsSRyYe92CxH1amvSrRpvMZ0RyU8YFU=";
            version = "1.0.38";
          })
          # Cookies.txt
          (createChromiumExtension {
            id = "cclelndahbckbenkjhflpdbgdldlbecc";
            sha256 = "sha256-K7DpVES1k6UwQaOHhSgBF5ce9EBNHRgg2RH3ZXk5y3Y=";
            version = "0.7.2";
          })
        ];
    };
  };
}
