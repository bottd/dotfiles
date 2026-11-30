{ pkgs, ... }:
{
  programs.obs-studio = {
    enable = true;
    plugins = [
      # GCC 16 makes -Wdiscarded-qualifiers an error, and upstream assigns
      # strrchr()'s const result to a char * (obs-utils.c). Drop once fixed.
      (pkgs.obs-studio-plugins.obs-advanced-masks.overrideAttrs (old: {
        env = (old.env or { }) // {
          NIX_CFLAGS_COMPILE = toString [
            (old.env.NIX_CFLAGS_COMPILE or "")
            "-Wno-error=discarded-qualifiers"
          ];
        };
      }))
    ];
  };

  # Shadow OBS's desktop entry to run unscaled — the preview's click
  # hit-testing is offset under 125% fractional scaling, so force OBS
  # (only) to 1x. UI is a bit small; the cursor lines up.
  xdg.desktopEntries."com.obsproject.Studio" = {
    name = "OBS Studio";
    genericName = "Streaming/Recording Software";
    exec = "env QT_QPA_PLATFORM=xcb QT_AUTO_SCREEN_SCALE_FACTOR=0 QT_SCALE_FACTOR=1 obs";
    icon = "com.obsproject.Studio";
    terminal = false;
    categories = [
      "AudioVideo"
      "Recorder"
    ];
    settings.StartupWMClass = "obs";
  };
}
