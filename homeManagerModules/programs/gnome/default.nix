{
  pkgs,
  lib,
  config,
  nixos-config,
  ...
}:
{
  options.sophrams.gnome.enable = lib.mkEnableOption "Soph Gnome";
  options.sophrams.gnome.blur = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Enable blur";
  };

  config = lib.mkIf config.sophrams.gnome.enable {
    services.gnome-keyring = {
      enable = true;
      components = [
        "pkcs11"
        "secrets"
      ];
    };

    xdg.configFile."goa-1.0/accounts.conf" = {
      force = true;
      text = ''
        [Account account_1770018240_0]
        Provider=webdav
        Identity=Soph
        PresentationIdentity=Soph@xn--wbrs17k.xn--55q89qy6p.com
        Uri=https://xn--wbrs17k.xn--55q89qy6p.com/remote.php/webdav
        CalendarEnabled=true
        CalDavUri=https://xn--wbrs17k.xn--55q89qy6p.com/remote.php/dav
        ContactsEnabled=true
        CardDavUri=https://xn--wbrs17k.xn--55q89qy6p.com/remote.php/dav
        FilesEnabled=true
        AcceptSslErrors=false

        [Account account_1784451317_0]
        Provider=imap_smtp
        Identity=r1n4@r1n4.eu
        PresentationIdentity=r1n4@r1n4.eu
        Enabled=true
        EmailAddress=r1n4@r1n4.eu
        Name=R1n4
        ImapHost=imap.mailbox.org
        ImapUserName=r1n4@mailbox.org
        ImapUseSsl=true
        ImapUseTls=false
        ImapAcceptSslErrors=false
        SmtpHost=smtp.mailbox.org
        SmtpUseAuth=true
        SmtpUserName=r1n4@mailbox.org
        SmtpAuthLogin=false
        SmtpAuthPlain=true
        SmtpUseSsl=true
        SmtpUseTls=false
        SmtpAcceptSslErrors=false
      '';
    };

    xdg.configFile."argos/10-ice-speed.5s.sh" = {
      force = true;
      executable = true;
      # See https://github.com/klegul/train-scripts-argos/blob/main/LICENSE for
      # license of script
      text = ''
        #!/usr/bin/env bash
        nmcli connection show --active | grep "WIFIonICE" > /dev/null 
        if  [ $? -eq 0 ];
        then
          output=$(${pkgs.lib.getExe pkgs.curlWithGnuTls} -s https://iceportal.de/api1/rs/status)

          if [ $(echo $output | wc -c) -gt 1 ];
          then	
            ice_speed=$(echo $output | ${pkgs.lib.getExe pkgs.jq} --raw-output ".speed")
            ice_speed="''${ice_speed%??}"
            internet=$(echo $output | ${pkgs.lib.getExe pkgs.jq} --raw-output ".internet")
        	 
            echo "$ice_speed km/h"
            echo "---"
            echo "Internet: $internet"
          else
            echo "---"
          fi
        else
          echo "---"
        fi
      '';
    };

    xdg.configFile."argos/10-ceske-drahy.5s.sh" = {
      force = true;
      executable = true;
      # See comment above
      text = ''
        #!/usr/bin/env bash
        nmcli connection show --active | grep "CDWiFi" > /dev/null 
        if  [ $? -eq 0 ];
        then
          output=$(${pkgs.lib.getExe pkgs.curlWithGnuTls} -s --insecure https://cdwifi.cz/portal/api/vehicle/realtime?localTime=$(($(${lib.getExe' pkgs.coreutils "date"} +%s) * 1000)))

          if [ $(echo $output | wc -c) -gt 1 ];
          then	
            speed=$(echo $output | ${pkgs.lib.getExe pkgs.jq} --raw-output ".speed")
            gps_lat=$(echo $output | ${pkgs.lib.getExe pkgs.jq} --raw-output ".gpsLat")
            gps_lng=$(echo $output | ${pkgs.lib.getExe pkgs.jq} --raw-output ".gpsLng")
        	 
            echo "$speed km/h"
            echo "---"
            echo "GPS Lat: $gps_lat"
            echo "GPS Lng: $gps_lng"
          else
            echo "---"
          fi
        else
          echo "---"
        fi
      '';
    };

    dconf.settings = {
      # Gnome backend settings
      "org/gnome/mutter" = {
        experimental-features = [ "scale-monitor-framebuffer" ];
        workspaces-only-on-primary = false;
      };

      "org/gnome/desktop/peripherals/touchpad" = {
        natural-scroll = true;
        tap-to-click = false;
        disable-while-typing = false;
        two-finger-scrolling-enabled = true;
      };

      "org/gnome/desktop/peripherals/mouse" = {
        accel-profile = "flat";
      };

      "org/gnome/desktop/wm/preferences" = {
        button-layout = "appmenu:minimize,maximize,close";
      };

      # Keybinds
      "org/gnome/desktop/wm/keybindings" = {
        switch-windows = [ "<Alt>Tab" ];
        switch-windows-backward = [
          "<Shift><Alt>Tab"
          "<Alt>Above_Tab"
        ];
        switch-applications = [ ];
        switch-applications-backward = [ ];
        close = [
          "<Alt>F4"
          "<Super>q"
        ];
      };

      "org/gnome/settings-daemon/plugins/media-keys" = {
        custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/files/"
        ];
      };

      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
        binding = "<Shift><Super>t";
        command = "${pkgs.lib.getExe pkgs.darkman} toggle";
        name = "Toggle dark mode";
      };

      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal" = {
        binding = "<Super>t";
        command = "${pkgs.lib.getExe config.programs.alacritty.package}";
        name = "Open a terminal";
      };

      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/files" = {
        binding = "<Super>e";
        command = "${pkgs.lib.getExe pkgs.nautilus} -w";
        name = "Launch a file explorer";
      };

      # Gnome frontend
      "org/gnome/desktop/interface" = {
        accent-color = "pink";
        show-battery-percentage = true;
        locate-pointer = true;
        gtk-enable-primary-paste = false;
        font-antialiasing = "rgba";
        font-hinting = "full";
      };

      "org/gnome/desktop/input-sources" = {
        sources = [
          "xkb"
          "us"
        ];
        xkb-options = [
          "terminate:ctrl_alt_bksp"
          "compose:ralt"
        ];
      };

      "org/gnome/desktop/background" = {
        picture-uri = "file://${nixos-config.sophrams.wallpaper.file}";
        picture-uri-dark = "file://${nixos-config.sophrams.wallpaper.file-dark}";
      };

      "org/gnome/settings-daemon/plugins/power" = {
        ambient-enabled = false;
        power-button-action = "interactive";
      };

      "org/gnome/settings-daemon/plugins/housekeeping" = {
        donation-reminder-enabled = false;
      };

      "org/gnome/calendar" = {
        active-view = "week";
      };

      "org/gnome/desktop/search-providers" = {
        sort-order = [
          "org.gnome.Settings.desktop"
          "org.gnome.Contacts.desktop"
          "org.gnome.Nautilus.desktop"
        ];
      };

      # Gnome Extensions
      "org/gnome/shell" = {
        disable-user-extensions = false;
        enabled-extensions =
          with pkgs.gnomeExtensions;
          [
            argos.extensionUuid
          ]
          ++ lib.optional config.sophrams.gnome.blur blur-my-shell.extensionUuid
          ++ lib.optional nixos-config.sophrams.gnome.cloudflare-warp pkgs.gnomeExtensions.cloudflare-warp-toggle.extensionUuid;
        disabled-extensions = [ ];
        favorite-apps = [
          "codium.desktop"
          "equibop.desktop"
          "chromium-browser.desktop"
          "org.gnome.Nautilus.desktop"
        ]
        ++ lib.optionals nixos-config.sophrams.steam.enable [ "steam.desktop" ]
        ++ lib.optionals nixos-config.sophrams.signal.enable [ "signal.desktop" ];
      };

      "org/gnome/shell/extensions/blur-my-shell/panel" = {
        brightness = 0.6;
        override-background-dynamically = true;
      };

      "org/gnome/tweaks" = {
        show-extensions-notice = false;
      };

      # Other apps

      ## Console
      "org/gnome/Console" = {
        theme = "auto";
      };

      ## Virt-manager
      "org/virt-manager/virt-manager/connections" = {
        autoconnect = [
          "qemu:///system"
          "qemu+ssh://sophia@mococo/system"
        ];
        uris = [
          "qemu+ssh://sophia@mococo/system"
          "qemu:///system"
        ];
      };
    };

    services.darkman.darkModeScripts.gnome = ''
      ${pkgs.lib.getExe pkgs.dconf} write /org/gnome/desktop/interface/color-scheme \"prefer-dark\"
      ${pkgs.lib.getExe' pkgs.glib "gsettings"} set org.gnome.desktop.interface gtk-theme 'Adwaita'
    '';

    services.darkman.lightModeScripts.gnome = ''
      ${pkgs.lib.getExe pkgs.dconf} write /org/gnome/desktop/interface/color-scheme \"default\"
      ${pkgs.lib.getExe' pkgs.glib "gsettings"} set org.gnome.desktop.interface gtk-theme 'Adwaita Dark'
    '';
  };
}
