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

  net = rec {
    stringToIpv6LocalPart =
      stringInQuestion: stringInQuestion |> builtins.hashString "sha1" |> hashToIpv6LocalPart;
    hashToIpv6LocalPart =
      hash:
      let
        part1 = builtins.substring 0 4 hash;
        part2 = builtins.substring 4 4 hash;
        part3 = builtins.substring 8 4 hash;
        part4 = builtins.substring 12 4 hash;
      in
      "${part1}:${part2}:${part3}:${part4}";
    mkIp = prefix: hostname: "${prefix}${stringToIpv6LocalPart hostname}";
  };
}
