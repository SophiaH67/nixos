{ self, ... }@inputs:
let
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
in
rec {
  filters =
    filters: list:
    pkgs.lib.foldr (filter: accumulator: builtins.filter filter accumulator) list filters;
  getConfigurationsWheres =
    whereFunctions:
    pkgs.lib.attrsToList self.nixosConfigurations |> filters whereFunctions |> pkgs.lib.listToAttrs;
  getConfigurationsWhere = whereFunction: getConfigurationsWheres [ whereFunction ];
  flakeMapToHostnameMap =
    flakeMap:
    pkgs.lib.attrsToList flakeMap
    |> map (i: {
      name = i.value.config.networking.hostName;
      inherit (i) value;
    })
    |> pkgs.lib.listToAttrs;
}
