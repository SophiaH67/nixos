{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.sophrams.zsh.enable = lib.mkEnableOption "Soph Zsh";

  config = lib.mkIf config.sophrams.zsh.enable {
    programs.zsh = {
      enable = true;
      dotDir = "${config.xdg.configHome}/zsh";

      autosuggestion.enable = true;
      autosuggestion.strategy = [
        "history"
        "completion"
      ];
      syntaxHighlighting.enable = true;
      initContent = lib.mkMerge [
        (lib.mkOrder 90 ''
          if [ -n "${"$"}{ZSH_DEBUGRC+1}" ]; then
            zmodload zsh/zprof
          fi
        '')
        (lib.mkOrder 1000 ''
          [[ ! -f ${./p10k.zsh} ]] || source ${./p10k.zsh}
          ${if config.programs.atuin.enable then "eval \"$(atuin init zsh)\"" else ""}
          alias fixlonghornpls="kubectl get pods -n longhorn-system | grep -e Error -e CrashLoopBackOff -e Unknown -e ContainerCreating | cut -d' ' -f 1 | xargs kubectl delete pod -n longhorn-system"
          alias fixkubepls="kubectl get pods -A | grep -e Error -e CrashLoopBackOff -e Unknown -e ContainerCreating | awk ' { printf \"kubectl delete pod -n %s %s\n\", \$1, \$2} ' | bash"
        '')
        (lib.mkOrder 9000 ''
          if [ -n "''${ZSH_DEBUGRC+1}" ]; then
            zprof
          fi
        '')
      ];
      plugins = [
        {
          name = "powerlevel10k";
          src = pkgs.zsh-powerlevel10k;
          file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
        }
      ];
      oh-my-zsh = {
        enable = true;
        plugins = [
          "git"
          "systemd"
          "rsync"
          "kubectl"
          "docker"
          "direnv"
        ];
      };
      shellAliases = {
        # Git push one-for-one
        gpofo = ''
          BRANCH=$(git rev-parse --abbrev-ref HEAD)
          for rev in $(git rev-list --reverse origin/$BRANCH..$BRANCH)
          do
            git push origin $rev:$BRANCH
          done'';
        # Git push single
        gps = ''
          BRANCH=$(git rev-parse --abbrev-ref HEAD)
          REVS=($(git rev-list --reverse origin/$BRANCH..$BRANCH))
          git push origin ''${REVS[1]}:$BRANCH
        '';
        unlock-ex-machina-vm = ''
          ${lib.getExe pkgs.openssh} -o "StrictHostKeyChecking=no" root@localhost -p 10022 cat /boot/secrets/disk-intermittent.age | ${lib.getExe pkgs.age} -d -i ~/.ssh/id_ed25519 | ${lib.getExe pkgs.openssh} -o "StrictHostKeyChecking=no" root@localhost -p 10022 sh -c "cat > /tmp/intermittent.key"
        '';
        unlock-ex-machina-node = toString (
          pkgs.writers.writeBash "unlock-ex-machina-node" ''
            ${lib.getExe pkgs.openssh} "root@$1" -p 2222 cat /boot/secrets/disk-intermittent.age | ${lib.getExe pkgs.age} -d -i ~/.ssh/id_ed25519 | ${lib.getExe pkgs.openssh} "root@$1" -p 2222 sh -c "cat > /tmp/intermittent.key"
          ''
        );
      };
    };
  };
}
