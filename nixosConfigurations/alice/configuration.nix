{
  lib,
  pkgs,
  config,
  inputs,
  ...
}:
{
  imports = [ ../rikka/configuration.nix ];

  home-manager.users.sophia.programs.git.signing.key = lib.mkForce "/home/sophia/.ssh/id_ed25519.pub";
  home-manager.users.sophia.programs.git.signing.format = lib.mkForce "ssh";
  home-manager.users.sophia.programs.git.settings.user.email = lib.mkForce "shage2@allegion.com";
  networking.hostName = lib.mkForce "alice";

  home-manager.users.sophia.programs.git.settings = {
    url = {
      "git@ssh.dev.azure.com:v3/ircost/SV_FW_Drivers/SV_FW_Drivers" = {
        insteadOf = "https://ircost@dev.azure.com/ircost/SV_FW_Drivers/_git/SV_FW_Drivers";
      };
      "git@ssh.dev.azure.com:v3/ircost/SV_FW_Drivers/DriverWrapper" = {
        insteadOf = "https://ircost@dev.azure.com/ircost/SV_FW_Drivers/_git/DriverWrapper";
      };
      "git@ssh.dev.azure.com:v3/ircost/SV_FW_Drivers/SecurityBlock" = {
        insteadOf = "https://ircost@dev.azure.com/ircost/SV_FW_Drivers/_git/SecurityBlock";
      };
      "git@ssh.dev.azure.com:v3/ircost/SV_FW_Drivers/driverwrapper-cs" = {
        insteadOf = "https://ircost@dev.azure.com/ircost/SV_FW_Drivers/_git/driverwrapper-cs";
      };
    };
  };

  home-manager.users.sophia.programs.vscodium.profiles.default.extensions =
    with pkgs.vscode-extensions; [

      ms-azuretools.vscode-containers
      humao.rest-client
      hashicorp.terraform
      (pkgs.vscode-utils.buildVscodeMarketplaceExtension rec {
        mktplcRef = {
          name = "csharp";
          version = "2.130.6-g84650eb758";
          publisher = "muhammad-sammy";
        };
        vsix = builtins.fetchurl {
          url = "https://openvsx.eclipsecontent.org/${mktplcRef.publisher}/${mktplcRef.name}/linux-x64/${mktplcRef.version}/${mktplcRef.publisher}.${mktplcRef.name}-${mktplcRef.version}@linux-x64.vsix";
          sha256 = "sha256-fqKkg7wUv69QyhrY/KZ5MEpoKhd9vUX6jnwvrkJSeK0=";
          name = "${mktplcRef.publisher}.${mktplcRef.name}-${mktplcRef.version}.vsix";
        };
      })
      (pkgs.vscode-utils.buildVscodeMarketplaceExtension rec {
        mktplcRef = {
          name = "cppdebug";
          version = "0.4.0";
          publisher = "KylinIdeTeam";
        };
        vsix = builtins.fetchurl {
          url = "https://openvsx.eclipsecontent.org/${mktplcRef.publisher}/${mktplcRef.name}/linux-x64/${mktplcRef.version}/${mktplcRef.publisher}.${mktplcRef.name}-${mktplcRef.version}@linux-x64.vsix";
          sha256 = "sha256-BJFnl7SNQ0ml8bB0KRNrwXGMRZK1AdpTwH5um6Mjd1o=";
          name = "${mktplcRef.publisher}.${mktplcRef.name}-${mktplcRef.version}.vsix";
        };
      })
    ];
  nixpkgs.overlays = [
    (_final: prev: {
      nuget-to-json = prev.nuget-to-json.overrideAttrs {
        src = builtins.fetchurl {
          url = "https://gist.githubusercontent.com/0qln/e25c9f73579e9724d6de458e41c89b01/raw/5a1bf0a4e0f596b60cd5ba2d7face2ed1220e265/nuget-to-json.sh";
          sha256 = "sha256-nm5M16u9k5SzTSTXrf9/7NB7sneUMFh9VqJXWhoenpw=";
        };
      };
    })
  ];

  environment.systemPackages = with pkgs; [
    teams-for-linux
    cmake
    libgcc
    gnumake
    eddie
    btop
    blender
    cura-appimage
    #(azure-cli.withExtensions [ azure-cli-extensions.azure-devops ])
    inputs.vcxproj2cmake.packages.${stdenv.hostPlatform.system}.default
    ghidra
    gcc-arm-embedded
    terraform
    nuget-to-json
    gdb
    lldb
  ];

  # For building aarch64
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  age.secrets.secret1.file = ../../secrets/secret1.age;
  environment.etc."secret1".source = config.age.secrets.secret1.path;
  environment.etc."secret1.src".text = config.age.secrets.secret1.path;

  programs.nix-ld.enable = true; # Needed for vscode gdb to work

  soph.gaming.enable = lib.mkForce false;
  home-manager.users.sophia = {
    soph.dev-vr.enable = lib.mkForce false;
    soph.music.ssh.user = "alice";
  };

  # For simonsvoss smartstick AX
  boot.kernelModules = [ "ftdi_sio" ];
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="drivers", ENV{DEVPATH}=="/bus/usb-serial/drivers/ftdi_sio", ATTR{new_id}="0403 c982"
  '';
}
