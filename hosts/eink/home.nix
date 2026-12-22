{ config, pkgs, ... }:
# Plasma + Kiri tuned for the e-ink panel: pure white, no gaps, no offset plate.
# The system half (hidden cursor, no KDE extras) is in ./default.nix.
let
  inherit (config.lib.ditherPress) colors;

  # The scheme's off-white (#fafbfc) is worse than pure white on e-ink.
  white = pkgs.runCommand "white.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
    magick -size 64x64 xc:white "$out"
  '';
in
{
  programs = {
    foliate.enable = true;
    zathura.enable = true;
  };

  plasma.wallpaper = {
    landscape = white;
    portrait = white;
  };

  kiri.settings = {
    layout = {
      gaps = 0;
      background-color = "#ffffff";
      border.inactive-color = colors.ink;
      # E-ink renders the plate's alpha as mud.
      shadow.off = { };
    };
    # Don't drag the cursor across the panel on keyboard focus changes.
    input.warp-mouse-to-focus = null;
  };

  xdg = {
    dataFile =
      config.lib.plasma.bind "nvim" "ghostty -e nvim" "Meta+N"
      // config.lib.plasma.bind "foliate" "foliate" "Meta+B";

    configFile = config.lib.plasma.autostart "eink-terminal" "ghostty";
  };
}
