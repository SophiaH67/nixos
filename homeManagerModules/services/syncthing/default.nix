{
  config,
  lib,
  nixos-config,
  self,
  ...
}:
let
  folders = {
    "/home/sophia/sync" = {
      id = "nei9h-knicz";
      devices = [
        "alice"
        "mococo"
        "ayumu"
        "rikka"
        "schwi"
      ];
      label = "Soph's Nix Syncing";
    };
    "/home/sophia/Documents/VRChat Assets" = {
      id = "dwz7u-ksw7k";
      devices = [
        "ayumu"
        "rikka"
        "mococo"
      ];
      label = "VRChat Assets";
    };
  };

  filteredFolders = lib.filterAttrs (
    n: v: builtins.elem nixos-config.networking.hostName v.devices
  ) folders;
in
{
  options.sophices.syncthing.enable = lib.mkEnableOption "Soph Syncthing";

  config = lib.mkIf config.sophices.syncthing.enable {
    assertions = [
      {
        assertion = nixos-config.sophices.isla.enable;
        message = "Can only use soph's syncthing config when in isla network!";
      }
    ];
    services.syncthing = {
      enable = true;
      overrideDevices = false;
      overrideFolders = false;
      guiAddress = "[::1]:8384";
      settings = {
        options = {
          listenAddresses = [ "tcp://[${nixos-config.sophices.isla.ip}]:59500" ];
          localAnnounceEnabled = false;
          relaysEnabled = false;
          urAccepted = -1;
        };
        devices = {
          mococo = {
            id = "6IPUJU4-PX3VFSP-EZ3PNAU-7CVOXAG-476QTZB-4DEORJB-NB4B2XQ-WF72BAN";
            addresses = [
              "tcp://[${self.nixosConfigurations.mococo.config.sophices.isla.ip}]:59500"
            ];
          };
          rikka = {
            id = "H57XCEM-AE6HEL7-AOXSSIY-4JDLLCD-PZTAQFB-QQZBX2C-7UQVDM6-5QBAVAM";
          };
          ayumu = {
            id = "3WOL2NN-YEMHJEJ-KQ3NWIZ-2ZVEK6S-N3ADXL3-VNPJCKB-3ZLFBEY-FIFYQQX";
          };
          alice = {
            id = "RXLKWVK-WRPWLP7-7ECMV7D-OJTTV6A-OTTDSX7-FFPLH7N-FDQLNBQ-FNUPGAV";
          };
          schwi = {
            id = "XHANRFQ-QYI5D4O-LX27INC-2MJUDIU-VH2HRI2-RWHZEQC-NB7XOGS-CBQCOQD";
          };
          "Yukihana Lamy".id = "RJR7AQT-7JBT6WJ-GXS2CHJ-5SVOIER-KNO2RJL-BYTHJOD-PTH3KJG-JGFDIAV";
        };
        folders = filteredFolders;
      };
    };
  };
}
