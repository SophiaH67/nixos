{
  config,
  lib,
  pkgs,
  ...
}:
# Thanks to
# https://github.com/ameertaweel/dotfiles/blob/f115124880205a4badf4b3e80ad3aa4c5d4b6a4d/devices/vg002/ssh-initrd.nix#L18
# for figuring this out. My sleep deprived ass was not able to figure this out
# by myself... And https://grahamc.com/blog/erase-your-darlings/ for the idea.
let
  initrdShell = pkgs.writeShellScriptBin "initrd_shell" ''
    echo "[SOPH] Importing pools..."
    zpool import -a
    echo "[SOPH] Loading zfs keys..."
    zfs load-key -a
    echo "[SOPH] Wiping root..."
    zfs rollback -r Fuwawa/local/root@blank
    echo "[SOPH] Killing zfs..."
    killall zfs
  '';
in
{
  options.sophices.boot-unlock.enable = lib.mkEnableOption "Soph boot-unlock";
  options.sophices.boot-unlock.tor = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Enable tor (needs imperative command to be ran for generating keys)";
  };

  # ssh-keygen -t rsa -N "" -f /boot/ssh_host_rsa_key
  config = lib.mkIf config.sophices.boot-unlock.enable {
    boot.kernelParams = [ "ip=dhcp" ];
    boot.initrd = {
      availableKernelModules = [ "r8169" ];
      network = {
        enable = true;
        ssh = {
          enable = true;
          port = 2222;
          authorizedKeys = config.users.users.sophia.openssh.authorizedKeys.keys;
          hostKeys = [ "/boot/ssh_host_rsa_key" ];
          shell = "${initrdShell}/bin/initrd_shell";
        };
      };

      extraUtilsCommands = lib.mkIf config.sophices.boot-unlock.tor ''
        copy_bin_and_libs ${pkgs.tor}/bin/tor
      '';
    };
  };
}
