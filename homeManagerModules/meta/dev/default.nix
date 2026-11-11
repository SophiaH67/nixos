{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.soph.dev.enable = lib.mkEnableOption "Soph Dev";

  config = lib.mkIf config.soph.dev.enable {
    home.packages = with pkgs; [
      kdePackages.kleopatra
      dbeaver-bin
      nixfmt
      dig
      file
      nmap
      lsof
      iperf
      dig
      pv
      # wireshark
      wget
      kubectl
      kubevirt
      cargo
      gcc
      rustfmt
      rustc
      github-cli
      openssl
      # librepcb
      kicad
      ghex
      binwalk
      bsdiff
      ghidra
      (qdiskinfo.override { themeBundle = qdiskinfo.themeBundles.aoi; })
      deploy-rs
    ];

    sophrams.vscode.enable = true;
    sophrams.gram.enable = true;
    sophrams.volute.enable = true;
    sophrams.librewolf.enable = true;
    sophrams.firefox.enable = true;
    sophrams.gpg.enable = true;
    sophrams.nix-index.enable = true;
  };
}
