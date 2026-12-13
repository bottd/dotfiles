# niri settings for the GPD Pocket 4. The pocket runs Plasma + Kiri, and
# kiri-setup's niri2kiri import (home/linux/plasma.nix) carries the layout
# block below into Kiri at each login, so this is the pocket's layout too.
#
# The connector is eDP-1 (see nixos-hardware gpd/pocket-4, which also pins the
# panel orientation via kernel `video=` — so niri lands landscape without a
# transform here). Verify with `niri msg outputs` if anything looks off.
_: {
  programs.niri.settings = {
    outputs."eDP-1" = {
      # The panel's native 60 Hz mode avoids driving it at 144 Hz on battery.
      mode = {
        width = 1600;
        height = 2560;
        refresh = 60.0;
      };
      # At ~343 dpi niri auto-picks 2.0, which is too big.
      scale = 1.5;
    };

    # An 8" screen shows one window at a time: columns open full width (the
    # shared default-column-width) and run to the trim, with no keyline, ring
    # or plate offset around them. Scrolling between columns is the layout.
    layout = {
      gaps = 0;
      focus-ring.enable = false;
      border.enable = false;
      shadow.enable = false;
      tab-indicator.hide-when-single-tab = true;
    };

    # The top-left corner is where a thumb rests on the pocket; it kept
    # opening the overview.
    gestures.hot-corners.enable = false;
  };
}
