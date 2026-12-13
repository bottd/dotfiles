{ lib, pkgs, ... }:
# What a Plasma login starts on the pocket, on top of home/linux/plasma.nix's
# kiri-setup. The static KDE settings are in ./plasma.nix.
let
  autostart = name: exec: {
    "autostart/${name}.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=${name}
      Exec=${exec}
      NoDisplay=true
      OnlyShowIn=KDE;
    '';
  };
in
{
  xdg.configFile =
    autostart "pocket-terminal" "ghostty"
    // autostart "pocket-no-panels" "kiri-setup no-panels"
    # Plasma's notification popups live in the panel's system tray, so without
    # a panel mako shows them (low battery, Wi-Fi).
    // autostart "pocket-notifications" (lib.getExe pkgs.mako)
    # KWin can't read these from home/linux/niri/host/pocket.nix.
    // autostart "pocket-display" "kscreen-doctor output.eDP-1.mode.1600x2560@60 output.eDP-1.scale.1.5"
    # The niri shell's Quickshell: the bar (tray, network, battery, clock;
    # no workspaces or window title under Plasma), the key overlay and the
    # level popups.
    # quickshell-shell (home/linux/niri/default.nix) sets the QML import path
    # the overlay's terminal needs; bare `qs` fails to load the config.
    // autostart "pocket-quickshell" "quickshell-shell";

  # keyd turns a Super tap into F13, which Plasma reads as Tools; that opens
  # the overlay, as XF86Tools does under niri. kiri-setup frees Tools from
  # System Settings, its default owner.
  xdg.dataFile."applications/pocket-key-overlay.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Key overlay
    Exec=qs ipc call key-overlay toggle
    NoDisplay=true
    StartupNotify=false
    X-KDE-GlobalAccel-CommandShortcut=true
    X-KDE-Shortcuts=Tools
  '';
}
