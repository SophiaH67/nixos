{ lib, pkgs, ... }:
{
  imports = [ ../master.nix ];

  services.ex-machina.enable = true;
  services.ex-machina.init = true;

  # Schwi is TV Machine
  sophices.builder.enable = lib.mkForce false;
  soph.base-gui.enable = true;
  powerManagement.cpuFreqGovernor = "performance";
  services.displayManager.gdm.autoSuspend = false;
  home-manager.users.sophia = {
    sophrams.gnome.blur = false;
    dconf.settings."org/gnome/desktop/screensaver".lock-enabled = false;
    dconf.settings."org/gnome/settings-daemon/plugins/power".sleep-inactive-ac-type = "nothing";
    soph.music.ssh.user = "alice";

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
  networking.firewall.allowedTCPPorts = [
    51593
    # Unifi
    5671
    8443
    8080
    6789
  ];
  networking.firewall.allowedUDPPorts = [
    5353
    # Unifi
    1900
    3478
    5514
    10001
    10101
  ];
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
  sophices.docker.enable = true;

  systemd.user.services.soph-loopback-interface = {
    description = "Soph loopback interface";
    serviceConfig = {
      ExecStart = pkgs.writeShellScript "soph-loopback-interface" ''
        ${lib.getExe' pkgs.pipewire "pw-loopback"} -m '[ FL FR]' --capture-props='media.class=Audio/Sink node.name=soph-sink'
      '';
      RemainAfterExit = "yes";
    };
    requires = [ "pipewire.service" ];
    after = [ "pipewire.service" ];
    wantedBy = [ "default.target" ];
    postStart = ''
      sleep 5

      LEFT_SPEAKER=alsa_output.usb-0ac8_Zgmicro_AUDIO_962810000000-00.iec958-stereo
      RIGHT_SPEAKER=alsa_output.usb-0ac8_Zgmicro_AUDIO_962810000000-00.2.iec958-stereo

      ${lib.getExe' pkgs.pipewire "pw-link"} soph-sink:monitor_FL $LEFT_SPEAKER:playback_FL
      ${lib.getExe' pkgs.pipewire "pw-link"} soph-sink:monitor_FL $LEFT_SPEAKER:playback_FR

      ${lib.getExe' pkgs.pipewire "pw-link"} soph-sink:monitor_FR $RIGHT_SPEAKER:playback_FL
      ${lib.getExe' pkgs.pipewire "pw-link"} soph-sink:monitor_FR $RIGHT_SPEAKER:playback_FR
    '';
  };
}
