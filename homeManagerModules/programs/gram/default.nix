{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophrams.gram.enable = lib.mkEnableOption "Soph Gram";

  config = lib.mkIf config.sophrams.gram.enable {
    programs.gram = {
      enable = true;
      settings = {
        autosave.after_delay.milliseconds = 250;
        vim_mode = true;
        base_keymap = "VSCode";
        ui_font_size = 14;
        buffer_font_size = 14;
        theme = {
          mode = "system";
          light = "Melange Light";
          dark = "Melange Dark";
        };
        preferred_line_length = 80;
        languages = {
          Rust = {
            format_on_save = "on";
            formatter = "language_server";
          };
          Nix = {
            format_on_save = "on";
            formatter = "language_server";
            language_servers = [
              "nixd"
              "!nil"
            ];
          };
          Markdown = {
            soft_wrap = "preferred_line_length";
            allow_rewrap = "anywhere";
          };
        };
      };
      extraPackages = with pkgs; [
        nixd
        vscode-json-languageserver
        yaml-language-server
        tailwindcss-language-server
        clang-tools
        rust-analyzer
      ];
    };
  };
}
