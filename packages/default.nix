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
    sophia-banner-html = import ./sophia-banner-html { inherit pkgs; };
    thirtyninec3-font = import ./thirtyninec3-font { inherit pkgs; };
    openssh-updated = import ./openssh-updated {
      inherit pkgs;
      lib = pkgs.lib;
    };
    soph-vr-mode = import ./soph-vr-mode {
      inherit inputs pkgs;
      lib = pkgs.lib;
    };
  }
)
