{
  config,
  lib,
  inputs,
  pkgs,
  self,
  ...
}:
{
  imports = [
    inputs.disko.nixosModules.disko
    inputs.nixos-generators.nixosModules.all-formats
  ];

  options.soph.base-gui.enable = lib.mkEnableOption "Soph Nixos Base-Gui";

  config = lib.mkIf config.soph.base-gui.enable {
    sophrams.gnome.enable = true;
    sophrams.gnome.autoLogin = "sophia";

    sophrams.niri.enable = true;
    sophrams.sway.enable = true;

    sophrams.chromium.enable = true;

    hardware.bluetooth.enable = true;
    hardware.bluetooth.settings = {
      General = {
        DeviceID = "bluetooth:004C:0000:0000";
      };
    };

    fonts.packages = with pkgs; [
      nerd-fonts._0xproto
      nerd-fonts.fira-code
      nerd-fonts.droid-sans-mono
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      self.packages.${stdenv.hostPlatform.system}.thirtyninec3-font
      dosis
      liberation_ttf
    ];

    services.earlyoom.enable = true;
    services.earlyoom.enableNotifications = true;
    services.earlyoom.freeMemThreshold = 2;

    sophrams.wallpaper.enable = true;

    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
    services.pulseaudio.enable = false;

    environment.variables.QT_QPA_PLATFORM = "wayland";

    home-manager.users.sophia = {
      soph.gui.enable = true;
      sophrams.gnome.enable = true;
    };
  };
}
