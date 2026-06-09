{ ... }:
{
  soph.microvm = {
    enable = true;
    cid = 23;

    nginx.enable = true;
  };

  networking.hostName = "stats";
  networking.domain = "soph.zip";
}
