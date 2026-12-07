{
  lib,
  pkgs,
  config,
  ...
}:
let
  orca-slicer = pkgs.symlinkJoin {
    name = "orca-slicer";
    paths = [ pkgs.orca-slicer ];
    buildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/orca-slicer \
        --prefix LC_ALL : C \
        --prefix MESA_LOADER_DRIVER_OVERRIDE : zink \
        --prefix WEBKIT_DISABLE_DMABUF_RENDERER : 1 \
        --prefix __EGL_VENDOR_LIBRARY_FILENAMES : ${pkgs.mesa}/share/glvnd/egl_vendor.d/50_mesa.json \
        --prefix GALLIUM_DRIVER : zink
    '';
  };
in
{
  networking.hostName = "ayumu";
  networking.domain = "dev.sophiah.gay";

  environment.systemPackages = [
    orca-slicer
    pkgs.nvtopPackages.nvidia
  ];

  sophices.boot-unlock.enable = false;
  sophices.boot-unlock.tor = true;
  sophices.syncthing.enable = true;
  soph.drawing.enable = true;

  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;
  };

  sophices.plymouth.enable = true;

  virtualisation.libvirtd = {
    enable = true;
    qemu.vhostUserPackages = with pkgs; [ virtiofsd ];
  };
  programs.virt-manager.enable = true;

  soph.dev.enable = true;
  soph.vr.enable = true;
  soph.comms.enable = true;

  soph.base.enable = true;

  services.earlyoom.enable = lib.mkForce false;

  home-manager.users.sophia.sophices.immich-uploader.folders = [
    "~/.local/share/Steam/steamapps/compatdata/438100/pfx/drive_c/users/steamuser/Pictures/VRChat"
  ];

  soph.system-email.enable = true;

  services.gnome.gnome-remote-desktop.enable = true;
  systemd.services.gnome-remote-desktop = {
    wantedBy = [ "graphical.target" ]; # for starting the unit automatically at boot
  };
  networking.firewall.allowedTCPPorts = [ 3389 ];
  services.flatpak.enable = true;
}
