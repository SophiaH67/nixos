{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  options.sophrams.discord.enable = lib.mkEnableOption "Soph Discord";

  config = lib.mkIf config.sophrams.discord.enable {
    # home.file."/home/sophia/.config/vesktop/settings/settings.json".force = true;

    programs.nixcord = {
      enable = true;
      discord.enable = false;
      equibop.enable = false;
      vesktop.enable = true;
      vesktop.package = inputs.nixpkgs-master.legacyPackages.${pkgs.stdenv.hostPlatform.system}.vesktop;
      config = {
        enableReactDevtools = true;
        autoUpdate = true;
        autoUpdateNotification = true;
        plugins = {
          betterGifAltText.enable = true;
          callTimer.enable = true;
          consoleShortcuts.enable = true;
          experiments.enable = true;
          fakeProfileThemes.enable = true;
          fixImagesQuality.enable = true;
          fixSpotifyEmbeds.enable = true;
          fixYoutubeEmbeds.enable = true;
          fullSearchContext.enable = true;
          mentionAvatars.enable = true;
          noDevtoolsWarning.enable = true;
          noF1.enable = true;
          reactErrorDecoder.enable = true;
          sortFriendRequests.enable = true;
          spotifyCrack.enable = true;
          themeAttributes.enable = true;
          unindent.enable = true;
          unlockedAvatarZoom.enable = true;
          userMessagesPronouns.enable = true;
          USRBG.enable = true;
          validUser.enable = true;
          viewIcons.enable = true;
          voiceChatDoubleClick.enable = true;
          volumeBooster.enable = true;
          youtubeAdblock.enable = true;
          webKeybinds.enable = true;
          alwaysTrust.enable = true;
          ClearURLs.enable = true;
          disableCallIdle.enable = true;
          implicitRelationships.enable = true;
          messageLatency.enable = true;
          noUnblockToJump.enable = true;
          oneko.enable = true;
          # oneko.speed = 10;
          # oneko.fps = 8;
          webScreenShareFixes.enable = true;
          XSOverlay.enable = config.soph.vr.enable;
          noBlockedMessages = {
            enable = true;
            hideBlockedUserReplies = true;
            ignoreMessages = true;
          };
        };
      };
    };
  };
}
