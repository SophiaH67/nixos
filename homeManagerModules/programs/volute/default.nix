{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophrams.volute.enable = lib.mkEnableOption "Soph Volute";

  config = lib.mkIf config.sophrams.volute.enable {
    programs.helix = {
      enable = true;
      # package = pkgs.helix.overrideAttrs {
      #   src = fetchGit {
      #     url = "https://codeberg.org/polyphony/volute.git";
      #     rev = "7abc9f70a812e5d16be8a7039129a93ac725c2a5";
      #     ref = "main";
      #   };
      # };
      extraPackages = with pkgs; [
        marksman
        clang-tools
        jq-lsp
        typescript-language-server
        nixd
      ];
    };
  };
}
