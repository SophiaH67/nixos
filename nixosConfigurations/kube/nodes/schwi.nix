{ lib, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;
  services.ex-machina.init = true;

  # Schwi is TV Machine
  soph.base-gui.enable = true;
  powerManagement.cpuFreqGovernor = "performance";
  services.displayManager.gdm.autoSuspend = false;
  home-manager.users.sophia = {
    sophrams.gnome.blur = false;
    dconf.settings."org/gnome/desktop/screensaver".lock-enabled = false;
    dconf.settings."org/gnome/settings-daemon/plugins/power".sleep-inactive-ac-type = "nothing";

    services.spotifyd = {
      enable = true;
      settings = {
        bitrate = 320;
        volume_normalisation = false;
        max_cache_size = 1000000000; # 1GB
        device_type = "car";
        device_name = "Schwi's SpotifyD";
        zeroconf_port = 51593;
        backend = "pulseaudio";
      };
    };
  };
  networking.firewall.allowedTCPPorts = [ 51593 ];
  networking.firewall.allowedUDPPorts = [ 5353 ];
  users.users.sophia.extraGroups = [
    "video"
    "render"
  ];
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
  };

  networking.hostName = "schwi";
  networking.domain = "ex-machina.sophiah.gay";
  services.gnome.gnome-remote-desktop.enable = true;
}
