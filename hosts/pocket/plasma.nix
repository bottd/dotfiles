{ lib, pkgs, ... }:
# Plasma + Kiri (system/nixOS/plasma.nix) with the KDE chrome stripped. The
# per-login half (no panels, Ghostty) is in ./home.nix.
{
  # SDDM preselects the last-used session, which would be niri. Offering only
  # Plasma makes it fall back to that.
  services = {
    displayManager.sessionPackages = lib.mkForce [
      pkgs.kdePackages.plasma-workspace.sessions
    ];

    # The niri module's Super tap → F13 (Tools), which hosts/pocket/home.nix
    # binds to the Quickshell key overlay, as under niri.
    keyd.enable = lib.mkForce true;

    # Plasma turns this on by default, and nixos-hardware only enables TLP
    # (./optimizations.nix tunes it) when it's off.
    power-profiles-daemon.enable = false;
  };

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    baloo-widgets
    discover
    dolphin-plugins
    elisa
    kate
    khelpcenter
    konsole
    krdp
    okular
    plasma-browser-integration
    plasma-workspace-wallpapers
  ];
  programs.kde-pim.enable = false;

  # [$i] locks a key, so nothing already in ~/.config can override it.
  environment.etc = lib.mapAttrs' (name: text: lib.nameValuePair "xdg/${name}" { inherit text; }) {
    # No splash screen.
    ksplashrc = ''
      [KSplash]
      Engine[$i]=none
      Theme[$i]=None
    '';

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

      # niri leaves a disabled shadow out of its KDL, so niri2kiri never
      # writes it back and the plate shadow from an older import would stick.
      [Script-kiri]
      shadowEnabled[$i]=false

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

    # Start clean, so a restored session doesn't double up Ghostty; log out
    # without the confirmation screen.
    ksmserverrc = ''
      [General]
      loginMode[$i]=emptySession
      confirmLogout[$i]=false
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

    # No file indexing.
    baloofilerc = ''
      [Basic Settings]
      Indexing-Enabled[$i]=false
    '';

    # No donation popups.
    kded6rc = ''
      [Module-donationmessage]
      autoload[$i]=false
    '';
  };
}
