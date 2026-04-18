{
  config,
  lib,
  pkgs,
  ...
}:
# Thanks to https://wiki.nixos.org/wiki/Remote_disk_unlocking#Bcachefs_unlocking
let
  unlockZfs = pkgs.writeShellScriptBin "unlock-zfs" ''
    echo "[SOPH] Importing pools..."
    zpool import -a

    echo "\n[SOPH] Loading zfs keys..."
    zfs load-key -a

    echo "\n[SOPH] Wiping root..."
    zfs rollback -r Fuwawa/local/root@blank

    echo "\n[SOPH] Killing zfs..."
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
      systemd = {
        enable = true;
        initrdBin = with pkgs; [
          zfs
          killall
        ];
        storePaths = [ "${unlockZfs}/bin/unlock-zfs" ];
        users.root.shell = "${unlockZfs}/bin/unlock-zfs";
      };
      availableKernelModules = [ "r8169" ];
      network = {
        enable = true;
        ssh = {
          enable = true;
          port = 2222;
          authorizedKeys = config.users.users.sophia.openssh.authorizedKeys.keys;
          hostKeys = [ "/boot/ssh_host_rsa_key" ];
        };
      };

      extraUtilsCommands = lib.mkIf config.sophices.boot-unlock.tor ''
        copy_bin_and_libs ${pkgs.tor}/bin/tor
      '';
    };
  };
}
