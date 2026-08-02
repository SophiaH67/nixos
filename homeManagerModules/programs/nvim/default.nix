{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophrams.nvim.enable = lib.mkEnableOption "Soph Neovim";

  config = lib.mkIf config.sophrams.nvim.enable {
    programs.nixvim = {
      enable = true;
      colorschemes.catppuccin.enable = true;
      plugins = {
        #lualine.enable = true;
        treesitter = {
          enable = true;
          autoLoad = true;
          highlight.enable = true;
          indent.enable = true;
          folding.enable = false;
        };
      };
      extraPlugins = with pkgs.vimPlugins; [
        ctrlp-vim
      ];
      lsp = {
        servers = {
          rust_analyzer = {
            enable = true;
          };
          nixd.enable = true;
          metals.enable = true;
          pylsp.enable = true;
          elixirls.enable = true;
          html.enable = true;
          cssls.enable = true;
          flow.enable = true;
          elmls.enable = true;
        };
      };
      extraPackages = with pkgs; [
        nodejs_24
        vscode-json-languageserver
        markdownlint-cli
        nixd
        basedpyright
        terraform-ls
        terraform-lsp

        nixfmt
        jq
      ];
    };
  };
}
