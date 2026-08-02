{
  lib,
  ...
}:
{
  options.soph.theme = lib.mkOption {
    description = "Soph Secure Mode";
    type = lib.types.attrs;
  };

  config = {
    soph.theme = {
      colors = rec {
        # HSL(340, 70%, 69%)
        black = "#191919";
        white = "#FEFFFE";
        red = "#E83F6F";
        orange = "#FF6C37";
        yellow = "#ECC30B";
        green = "#1CFEBA";
        blue = "#7692FF";
        cyan = "#7ACBF5";
        purple = "#6247AA";
        magenta = "#EA3788";
        pink = "#FF96B0";
        primary = pink;
        secondary = green;
        tertiary = cyan;
      };
    };
  };
}
