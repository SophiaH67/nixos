{
  lib,
  config,
  nixos-config,
  pkgs,
  ...
}:
{
  options.sophrams.sway.enable = lib.mkOption {
    type = lib.types.bool;
    default = nixos-config.sophrams.sway.enable;
    description = "Soph Sway";
  };

  config = lib.mkIf config.sophrams.sway.enable {
    home.packages = with pkgs; [
      rofi
      playerctl
      brightnessctl
    ];
    wayland.windowManager.sway = {
      enable = true;
      package = null;
      config = {
        modifier = "Mod4";
        terminal = lib.getExe config.programs.kitty.package;
        startup = [
          {
            command = "soph-awwwd";
            always = true;
          }
          { command = "dbus-update-activation-environment --systemd --all"; }
        ];
        fonts = {
          names = [ "CaskaydiaCove Nerd Font" ];
          size = 10.0;
          style = "Normal";
        };
        seat."*" = {
          xcursor_theme = "${config.gtk.cursorTheme.name} ${toString config.gtk.cursorTheme.size}";
        };
        input."*" = {
          dwt = "disabled";
          tap = "disabled";
          natural_scroll = "enabled";
          middle_emulation = "disabled";
        };
        output = {
          eDP-1 = {
            scale = "1.5";
          };
        };
        keybindings = {
          "Mod4+0" = "workspace number 10";
          "Mod4+1" = "workspace number 1";
          "Mod4+2" = "workspace number 2";
          "Mod4+3" = "workspace number 3";
          "Mod4+4" = "workspace number 4";
          "Mod4+5" = "workspace number 5";
          "Mod4+6" = "workspace number 6";
          "Mod4+7" = "workspace number 7";
          "Mod4+8" = "workspace number 8";
          "Mod4+9" = "workspace number 9";
          "Mod4+Down" = "focus down";
          "Mod4+Left" = "focus left";
          "Mod4+Return" = "exec ${config.wayland.windowManager.sway.config.terminal}";
          "Mod4+t" = "exec ${config.wayland.windowManager.sway.config.terminal}";
          "Mod4+Right" = "focus right";
          "Mod4+Shift+0" = "move container to workspace number 10";
          "Mod4+Shift+1" = "move container to workspace number 1";
          "Mod4+Shift+2" = "move container to workspace number 2";
          "Mod4+Shift+3" = "move container to workspace number 3";
          "Mod4+Shift+4" = "move container to workspace number 4";
          "Mod4+Shift+5" = "move container to workspace number 5";
          "Mod4+Shift+6" = "move container to workspace number 6";
          "Mod4+Shift+7" = "move container to workspace number 7";
          "Mod4+Shift+8" = "move container to workspace number 8";
          "Mod4+Shift+9" = "move container to workspace number 9";
          "Mod4+Shift+Down" = "move down";
          "Mod4+Shift+Left" = "move left";
          "Mod4+Shift+Right" = "move right";
          "Mod4+Shift+Up" = "move up";
          "Mod4+Shift+c" = "reload";
          "Mod4+Shift+e" =
            "exec swaynag -t warning -m 'You pressed the exit shortcut. Do you really want to exit sway? This will end your Wayland session.' -b 'Yes, exit sway' 'swaymsg exit'";
          "Mod4+Shift+h" = "move left";
          "Mod4+Shift+j" = "move down";
          "Mod4+Shift+k" = "move up";
          "Mod4+Shift+l" = "move right";
          "Mod4+Shift+minus" = "move scratchpad";
          "Mod4+Shift+q" = "kill";
          "Mod4+Shift+space" = "floating toggle";
          "Mod4+Up" = "focus up";
          "Mod4+a" = "focus parent";
          "Mod4+b" = "splith";
          "Mod4+e" = "layout toggle split";
          "Mod4+f" = "fullscreen toggle";
          "Mod4+h" = "focus left";
          "Mod4+j" = "focus down";
          "Mod4+k" = "focus up";
          "Mod4+l" = "focus right";
          "Mod4+minus" = "scratchpad show";
          "Mod4+r" = "mode resize";
          "Mod4+s" = "layout stacking";
          "Mod4+space" = "focus mode_toggle";
          "Mod4+v" = "splitv";
          "Mod4+w" = "layout tabbed";
          "Mod4+q" = "kill";
          "Mod4+Shift+t" = "exec darkman toggle";
          "Mod4+d" = "exec rofi -show drun";
          "Mod4" = "exec rofi -show drun";
          "XF86AudioPlay" = "exec playerctl play-pause";
          "XF86AudioNext" = "exec playerctl next";
          "XF86AudioPrev" = "exec playerctl previous";
          "XF86AudioRaiseVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@ +5%";
          "XF86AudioLowerVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@ -5%";
          "XF86AudioMute" = "exec pactl set-sink-mute @DEFAULT_SINK@ toggle";
          "XF86MonBrightnessDown" = "exec brightnessctl set 5%-";
          "XF86MonBrightnessUp" = "exec brightnessctl set 5%+";
        };
      };
      extraConfig = ''
        blur enable
        blur_passes 3
        blur_contrast 0.9

        shadows enable
        shadow_blur_radius 35
        shadow_color #0000007F

        gaps inner 8

        include ${config.xdg.configHome}/sway/_theme
      '';
      # Fixes signal
      extraSessionCommands = ''
        export XDG_CURRENT_DESKTOP="sway:gnome"
      '';
    };

    home.activation.createSwayThemeIfNotExistant = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ ! -f "${config.xdg.configHome}/sway/_theme" ]; then
        mkdir -p "${config.xdg.configHome}/sway"
        ln -s "${./catppuccin-latte}" "${config.xdg.configHome}/sway/_theme";
      fi
    '';

    # todo: sway reload is broken
    services.darkman.darkModeScripts.sway = ''
      ln -fs ${./catppuccin-mocha} ${config.xdg.configHome}/sway/_theme
      SWAYSOCK=$XDG_RUNTIME_DIR/sway-ipc.$UID.$(pgrep -x sway).sock swaymsg reload
    '';

    services.darkman.lightModeScripts.sway = ''
      ln -fs ${./catppuccin-latte} ${config.xdg.configHome}/sway/_theme
      SWAYSOCK=$XDG_RUNTIME_DIR/sway-ipc.$UID.$(pgrep -x sway).sock swaymsg reload
    '';
  };
}
