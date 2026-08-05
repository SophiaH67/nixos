# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
{
  imports = [ inputs.nixos-hardware.nixosModules.framework-13th-gen-intel ];

  networking.hostName = "rikka";

  # Docker shenanigans
  virtualisation.docker.enable = true;

  programs.virt-manager.enable = true;
  users.groups.libvirtd.members = [ "sophia" ];
  virtualisation.libvirtd.enable = true;
  virtualisation.spiceUSBRedirection.enable = true;

  environment.systemPackages = with pkgs; [
    ntfs3g
    networkmanager-openvpn
    networkmanager-vpnc
    vpnc
    openvpn
    android-tools
    monero-gui
    electrum
  ];

  services.protonmail-bridge.enable = true;

  programs.calls.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.

  networking.extraHosts = ''
    127.0.0.1     fritz.box
    # Generated from asking 172.18.0.1 on an ice
    100.64.1.2 login.wifionice.de
    172.18.1.110  iceportal.de
    172.18.1.110  zugportal.de
    172.18.1.110  www.iceportal.de
    172.18.1.100 filme-serien.iceportal.de
    172.18.1.100 api.filme-serien.iceportal.de
    172.18.1.100 assets.filme-serien.iceportal.de
    10.1.0.2 wifi.sncf
    10.97.0.1 dsbwifi.dk
    10.200.0.10 cdwifi.cz
  '';

  networking.networkmanager.dispatcherScripts = [
    {
      source = pkgs.writeText "wifi-bahn-autologin" ''
        if [ "$2" != "up" ]; then
          exit
        fi

        WIFI_NAME=$(${pkgs.networkmanager}/bin/nmcli -f 802-11-wireless.ssid con show $CONNECTION_UUID | cut -c22- | ${lib.getExe pkgs.gawk} '{$1=$1};1')
        logger "Device $DEVICE_IFACE coming up. Connected to $WIFI_NAME"

        if [ "$WIFI_NAME" == "WIFI@DB" ]; then
          logger "WIFI@DB detected. Running CNA logon!"

          ${lib.getExe pkgs.curlWithGnuTls} --connect-to wifi.bahn.de:443:10.101.8.121:443 'https://wifi.bahn.de/cna/logon' -H 'sec-ch-ua-platform: "Linux"' -H 'X-Csrf-Token: csrf' -H 'Referer: https://wifi.bahn.de/cna/' -H 'Content-type: application/json' --data-raw '{}'
          exit
        elif [ "$WIFI_NAME" == "DBLounge" ]; then
          logger "DB Lounge WiFi detected. Running logon!"

          ${lib.getExe pkgs.curlWithGnuTls} --connect-to wifi.bahn.de:443:185.109.152.241:443 'https://wifi.bahn.de/login' -H 'Content-Type: application/x-www-form-urlencoded' --data-raw 'login=oneclick'
          exit
        elif [ "$WIFI_NAME" == "KEOLIS Nederland" ]; then
          logger "Keoliss WiFi detected. Running CNA"

          ${lib.getExe pkgs.curlWithGnuTls} --connect-to www.ombord.info:443:10.101.0.1:443 'https://www.ombord.info/hotspot/hotspot.cgi?method=login&url=https%3A%2F%2Fkeolisnederland.on.icomera.com%2F%3Fsuccess%3Dtrue%26correlationId%3Da7a6c1ae-08f0-4fb7-97a7-2055dd1551c2&onerror=https%3A%2F%2Fkeolisnederland.on.icomera.com%2F%3Ferror%3Dtrue%26correlationId%3Da7a6c1ae-08f0-4fb7-97a7-2055dd1551c2' -H 'Referer: https://keolisnederland.on.icomera.com/'
        elif [ "$WIFI_NAME" == "OEBB" ]; then
          logger "ÖBB WiFi detected. Asking politely in Austrian!"

          ${lib.getExe pkgs.curlWithGnuTls} --connect-to railnet.oebb.at:443:172.19.5.2:443 'https://railnet.oebb.at/en/connecttoweb' -H 'Content-Type: application/x-www-form-urlencoded' -H 'Origin: https://railnet.oebb.at' --data-raw '_token=SVlTuLVs9GQmlQW7xfg0w9OqsRKLyWqYSgndjx63&_ceid=1245&checkit=on&form_type=registration'
        elif [ "$WIFI_NAME" == "_SNCF_WIFI_INOUI" ]; then
          logger "Smelling stinky bread; bypassing..."
          ${lib.getExe pkgs.curlWithGnuTls} 'https://wifi.sncf/router/api/connection/activate/auto' -H 'content-type: application/json' --data-raw '{"without21NetConnection":false}'
        elif [ "$WIFI_NAME" == "WIFIonICE" ]; then
          ${lib.getExe pkgs.curlWithGnuTls} https://login.wifionice.de/auth_register_online -H 'Content-Type: application/x-www-form-urlencoded' --data-raw 'enc_url=&tncs=true'
        elif [ "$WIFI_NAME" == "DSB_Wi-Fi" ]; then
          ${lib.getExe pkgs.curlWithGnuTls} 'https://dsbwifi.dk/login.php' --data-raw 'language=dk'
        elif [ "$WIFI_NAME" == "CDWiFi" ]; then
          ${lib.getExe pkgs.curlWithGnuTls} --insecure 'https://cdwifi.cz/portal/api/vehicle/gateway/user/authenticate?category=internet&url=https%3A%2F%2Fcdwifi.cz%2Fportal%2Fapi%2Fvehicle%2Fgateway%2Fuser%2Fsuccess&onerror=https%3A%2F%2Fcdwifi.cz%2Fportal%2Fapi%2Fvehicle%2Fgateway%2Fuser%2Ferror'
        else
          logger "Connected to \"$WIFI_NAME\", not any db wifi. Ignoring..."
        fi
      '';
      type = "basic";
    }
  ];

  services.fprintd.enable = true;
  services.fprintd.tod.enable = true;
  services.fprintd.tod.driver = pkgs.libfprint-2-tod1-goodix;

  age.secrets.secret1.file = ../../secrets/secret1.age;
  environment.etc."secret1".source = config.age.secrets.secret1.path;

  soph.drawing.enable = true;
  sophices.plymouth.enable = true;
  sophices.cloudflare-warp.enable = false;
  soph.secure.enable = true;
  sophrams.kodi.enable = true;

  boot.loader.systemd-boot.configurationLimit = lib.mkForce 10;

  services.hardware.bolt.enable = true;

  soph.dev.enable = true;
  soph.comms.enable = true;

  services.thermald.enable = true;

  soph.base.enable = true;

  home-manager.users.sophia.soph.dev-vr.enable = true;

  networking.useNetworkd = true;
  systemd.services.systemd-networkd-wait-online.enable = lib.mkForce false;
  systemd.services.NetworkManager-wait-online.enable = false;

  services.flatpak.enable = true;
  services.displayManager.defaultSession = "sway";
}
