{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophrams.nix-index.enable = lib.mkEnableOption "Soph Nix-index";

  config = lib.mkIf config.sophrams.nix-index.enable {
    programs.nix-index = {
      enable = true;
      enableZshIntegration = config.sophrams.zsh.enable;
    };
  };
}
