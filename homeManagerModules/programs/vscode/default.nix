{
  config,
  lib,
  pkgs,
  nixos-config,
  ...
}:
{
  options.sophrams.vscode.enable = lib.mkEnableOption "Soph VSCode";

  config = lib.mkIf config.sophrams.vscode.enable {
    home.packages = with pkgs; [
      markdownlint-cli2
      dotnet-sdk_10
    ];

    programs.vscode = {
      enable = true;
      # https://www.reddit.com/r/NixOS/comments/15mohek/installing_vscode_extensions_with_homemanager_not/
      mutableExtensionsDir = false;
      package = pkgs.vscodium-fhs;
      profiles.default = {
        userSettings = {
          git.confirmSync = false;
          git.enableSmartCommit = true;
          git.autofetch = true;
          git.replaceTagsWhenPull = true;
          git.autoStash = true;
          editor.cursorSmoothCaretAnimation = "on";
          files.autoSave = "afterDelay";
          terminal.integrated.enableMultiLinePasteWarning = false;
          prohe.serverAddress = "ws://192.168.67.26:12345";
          prohe.typingWindow = 10000;
          prohe.vibrationMax = 1;
          workbench.iconTheme = "material-icon-theme";
          workbench.editor.wrapTabs = true;
          window.autoDetectColorScheme = true;
          workbench.colorTheme = "98878c8e-9f91-4e25-930d-dd7d280d9e35";
          workbench.preferredDarkColorTheme = "5412c41d-f76b-4488-85a7-1ae1a63bbfcc";
          editor.fontFamily = "'Cascadia Code',Consolas, 'Courier New', monospace";
          terminal.integrated.stickyScroll.enabled = false;
          terminal.integrated.fontFamily = "Cascadia Code NF";
          chat.disableAIFeatures = true;
          nix.enableLanguageServer = true;
          nix.serverPath = "${pkgs.nixd}/bin/nixd";
          editor.rulers = [
            80
          ];
          diffEditor.ignoreTrimWhitespace = false;
          dotnetAcquisitionExtension.sharedExistingDotnetPath = pkgs.lib.getExe pkgs.dotnet-sdk_10;
          "csharp.suppressBuildAssetsNotification" = true;
          workbench.settings.showAISearchToggle = false;
          git.addAICoAuthor = "off";
          gitlens.ai.enabled = false;
          dotnet.server.path = "${pkgs.omnisharp-roslyn}/lib/omnisharp-roslyn/OmniSharp.dll";
          razor.languageServer.directory = "${pkgs.rzls}/lib/rzls";
          omnisharp.path = "${pkgs.omnisharp-roslyn + "/bin/OmniSharp"}";
        };
        extensions =
          with pkgs.vscode-extensions;
          [
            yzhang.markdown-all-in-one
            github.vscode-pull-request-github
            github.vscode-github-actions
            ms-vscode-remote.remote-ssh
            yoavbls.pretty-ts-errors
            pkief.material-icon-theme
            esbenp.prettier-vscode
            eamodio.gitlens
            leonardssh.vscord
            jnoortheen.nix-ide
            llvm-vs-code-extensions.vscode-clangd
            llvm-vs-code-extensions.lldb-dap
            ms-vscode.cmake-tools
            ms-dotnettools.vscode-dotnet-runtime
            mkhl.direnv
            ms-vscode.hexeditor
            wakatime.vscode-wakatime
            ms-python.black-formatter
            bradlc.vscode-tailwindcss
            ms-python.python
            davidanson.vscode-markdownlint
            rust-lang.rust-analyzer
            golang.go
            ms-python.debugpy
            ms-azuretools.vscode-containers
            hashicorp.terraform
            humao.rest-client
            (pkgs.vscode-utils.buildVscodeMarketplaceExtension rec {
              mktplcRef = {
                name = "csharp";
                version = "2.130.6-g84650eb758";
                publisher = "muhammad-sammy";
              };
              vsix = builtins.fetchurl {
                url = "https://openvsx.eclipsecontent.org/muhammad-sammy/csharp/linux-x64/${mktplcRef.version}/muhammad-sammy.csharp-${mktplcRef.version}@linux-x64.vsix";
                sha256 = "sha256-fqKkg7wUv69QyhrY/KZ5MEpoKhd9vUX6jnwvrkJSeK0=";
                name = "${mktplcRef.publisher}.${mktplcRef.name}-${mktplcRef.version}.vsix";
              };
            })
          ]
          ++ pkgs.vscode-utils.extensionsFromVscodeMarketplace [
            {
              name = "doki-theme";
              publisher = "unthrottled";
              version = "88.1.18";
              sha256 = "7Ditwj7U26t3v4ofpqw/sHar6uE46E4DWVwGZjziZfM=";
            }
            {
              name = "emoji";
              publisher = "perkovec";
              version = "1.0.1";
              sha256 = "vHKmXbeXKRyVqLuhvFagv9Q1WdHNL7a0q+rgOGOFi5o=";
            }
            {
              name = "vscode-conventional-commits";
              publisher = "vivaxy";
              version = "1.27.0";
              sha256 = "yZ3pVBJGcwSNlN7LvFppAuNomxlQDTvA42kUpsZLj7Y=";
            }
            {
              name = "kdl";
              publisher = "kdl-org";
              version = "2.1.3";
              sha256 = "Jssmb5owrgNWlmLFSKCgqMJKp3sPpOrlEUBwzZSSpbM=";
            }
            {
              name = "sqlite-viewer";
              publisher = "qwtel";
              version = "26.2.5";
              sha256 = "mPzgci1hgjCmdylQd6co/WLsJJGFl8FRjXsWWoqB5oQ=";
            }
            {
              name = "vscode-ini";
              publisher = "leezgion";
              version = "0.2.0";
              sha256 = "kjXp3zCBJitYHs3/P9cM1H5NDw3wvjwwdcoIGfmBNWQ=";
            }
          ];
        keybindings = [
          {
            key = "ctrl+q";
            command = "-workbench.action.quit";
          }
        ];
      };
    };
  };
}
