{ lib, ... }:
# Plasma + Kiri (system/nixOS/plasma.nix) with the KDE chrome stripped, beyond
# system/nixOS/plasma-lite.nix. The per-login half (no panels, Ghostty) is in ./home.nix.
{
  imports = [ ../../system/nixOS/plasma-lite.nix ];

  services = {
    # Tap Super to emit F13 (Tools), which ./home.nix binds to the Quickshell
    # key overlay, while preserving Super as the modifier for chords.
    keyd = {
      enable = true;
      keyboards.default = {
        ids = [ "*" ];
        settings = {
          global.overload_tap_timeout = 200;
          main.meta = "overload(meta, f13)";
        };
      };
    };

    # Plasma turns this on by default, and nixos-hardware only enables TLP
    # (./optimizations.nix tunes it) when it's off.
    power-profiles-daemon.enable = false;
  };

  # [$i] locks a key, so nothing already in ~/.config can override it.
  environment.etc = lib.mapAttrs' (name: text: lib.nameValuePair "xdg/${name}" { inherit text; }) {
    # No Plasma animations (Kiri's scrolling has its own) or event sounds.
    kdeglobals = ''
      [KDE]
      AnimationDurationFactor[$i]=0

      [Sounds]
      Enable[$i]=false
    '';

    kwinrc = ''
      [Plugins]
      blurEnabled[$i]=false
      shakecursorEnabled[$i]=false
      screenedgeEnabled[$i]=false
      slidingpopupsEnabled[$i]=false
      dialogparentEnabled[$i]=false
      fadingpopupsEnabled[$i]=false
      loginEnabled[$i]=false
      logoutEnabled[$i]=false
      squashEnabled[$i]=false

      [org.kde.kdecoration2]
      BorderSize[$i]=None
      BorderSizeAuto[$i]=false
    '';

    # Kiri hides tiled windows' titlebars; this squares off what's left
    # (floating dialogs): no soft drop shadow under them.
    breezerc = ''
      [Common]
      ShadowSize[$i]=ShadowNone
    '';

    # No bouncing launch cursor.
    klaunchrc = ''
      [FeedbackStyle]
      BusyCursor[$i]=false
      TaskbarButton[$i]=false
    '';

    # The lit panel is the biggest battery draw (~7 W idle vs ~4.3 W off):
    # dim after a minute on battery, off after two. Sleep is "Standby, then
    # hibernate" (SleepMode 3), so a long sleep hibernates after
    # HibernateDelaySec (./optimizations.nix).
    powerdevilrc = ''
      [Battery][Display]
      DimDisplayWhenIdle[$i]=true
      DimDisplayIdleTimeoutSec[$i]=60
      TurnOffDisplayWhenIdle[$i]=true
      TurnOffDisplayIdleTimeoutSec[$i]=120

      [AC][SuspendAndShutdown]
      SleepMode[$i]=3

      [Battery][SuspendAndShutdown]
      SleepMode[$i]=3

      [LowBattery][SuspendAndShutdown]
      SleepMode[$i]=3
    '';

    # No donation popups.
    kded6rc = ''
      [Module-donationmessage]
      autoload[$i]=false
    '';
  };
}
