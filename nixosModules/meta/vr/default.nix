{
  config,
  pkgs,
  lib,
  self,
  ...
}:
{
  options.soph.vr.enable = lib.mkEnableOption "Soph VR Things";

  config = lib.mkIf config.soph.vr.enable {
    # https://lvra.gitlab.io/docs/fossvr/xrizer/
    nixpkgs.overlays = [
      (final: prev: {
        xrizer = prev.xrizer.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [
            # Fixes hands snapping to head in hand tracking mode
            (builtins.fetchurl {
              url = "https://patch-diff.githubusercontent.com/raw/Supreeeme/xrizer/pull/261.patch";
              sha256 = "sha256-10mktNIYDMM7ae7awSAamt52HozesjB4ZiLQ4/rZl0g=";
            })
          ];
        });

        oscavmgr = prev.oscavmgr.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [
            ./check-address-before-setting.patch
            ./check-received-osc-path-before-writing.patch
          ];
        });
      })
    ];
    environment.variables = {
      STEAMVR_LH_ENABLE = "1";
      XRT_OPOSITOR_COMPUTE = "1";
      WMR_HANDTRACKING = "0";
    };

    environment.systemPackages = [
      pkgs.tmux
      pkgs.android-tools
      pkgs.xrizer
      pkgs.oscavmgr
      self.packages.${pkgs.stdenv.hostPlatform.system}.soph-vr-mode
    ];
    sophrams.vrcx.enable = true;

    services.wivrn = {
      enable = true;
      openFirewall = true;
      autoStart = true;
      package = (pkgs.wivrn.override { cudaSupport = true; }).overrideAttrs (oldAttrs: {
        cudaSupport = true;
        preFixup = (oldAttrs.preFixup or [ ]) ++ [
          ''
            wrapProgram "$out/bin/wivrn-server" \
              --prefix LD_LIBRARY_PATH : ${
                lib.makeLibraryPath [
                  pkgs.sdl2-compat
                  pkgs.udev
                ]
              }
          ''
        ];
      });
      monadoEnvironment = {
        WIVRN_USE_STEAMVR_LH = "1";
        LH_DISCOVER_WAIT_MS = "6000";
      };

      config = {
        enable = true;
        json = {
          # 100 Mb/s
          bitrate = 100000000;
          encoders = [
            {
              encoder = "nvenc";
              codec = "h264";
            }
          ];
          application = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.soph-vr-mode
          ];
          use-steamvr-lh = true;
          openvr-compat-path = "${pkgs.xrizer}/lib/xrizer";
        };
      };
    };

    users.users.sophia.packages = with pkgs; [
      motoc
      wayvr
    ];

    # Clicking "applications" crashes in wlx-overlay-s because too many files
    # This is my attempt at fixing
    security.pam.loginLimits = [
      {
        domain = "*";
        type = "soft";
        item = "nofile";
        value = "8192";
      }
    ];
  };
}
