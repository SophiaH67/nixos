{ self, ... }@inputs:
let
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
in
rec {
  filters =
    filters: list:
    pkgs.lib.foldr (filter: accumulator: builtins.filter filter accumulator) list filters;
  getConfigurationsListWheres =
    whereFunctions: pkgs.lib.attrsToList self.nixosConfigurations |> filters whereFunctions;
  getConfigurationsWheres =
    whereFunctions: (getConfigurationsListWheres whereFunctions) |> pkgs.lib.listToAttrs;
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
    stringToIpv6LocalParts =
      numberOfParts: stringInQuestion:
      stringInQuestion |> builtins.hashString "sha1" |> hashToIpv6LocalParts numberOfParts;
    hashToIpv6LocalParts =
      numberOfParts: hash:
      builtins.foldl' (acc: cur: "${acc}:${hashToIpv6LocalPart cur hash}") "" (
        builtins.genList (x: x) numberOfParts
      );
    hashToIpv6LocalPart = index: hash: builtins.substring (4 * index) 4 hash;
    mkIp =
      prefix: numberOfParts: hostname:
      "${prefix}${stringToIpv6LocalParts numberOfParts hostname}";
  };

  ssh = {
    personal = {
      soph-rikka = builtins.readFile ./soph-rikka.pub;
    };
    devices = {
      rikka = builtins.readFile ./rikka.pub;
    };
  };
}
