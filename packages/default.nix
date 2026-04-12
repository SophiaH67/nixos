{ nixpkgs, ... }@inputs:
let
  systems = [
    "x86_64-linux"
    "aarch64-linux"
  ];

  forAllSystems =
    f:
    builtins.listToAttrs (
      map (system: {
        name = system;
        value = f system;
      }) systems
    );
in
forAllSystems (
  system:
  let
    pkgs = import nixpkgs { inherit system; };
  in
  {
    archivemail = import ./archivemail { inherit pkgs; };
    thirtyninec3-font = import ./thirtyninec3-font { inherit pkgs; };
    soph-vr-mode = import ./soph-vr-mode {
      inherit inputs pkgs;
      lib = pkgs.lib;
    };
    openvr-lighthouse-manager-linux = import ./openvr-lighthouse-manager-linux { inherit pkgs; };
  }
)
