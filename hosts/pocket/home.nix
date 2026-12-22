{
  config,
  lib,
  pkgs,
  ...
}:
# What a Plasma login starts on the pocket, on top of home/linux/plasma.nix's
# kiri-setup. The static KDE settings are in ./plasma.nix.
let
  inherit (config.lib.plasma) autostart;
  press = config.lib.ditherPress;
in
{
  imports = [ ../../home/linux/quickshell ];

  # An 8" screen shows one window at a time: columns open full width and run to
  # the trim, with no keyline or plate offset around them.
  kiri.settings = {
    layout = {
      gaps = 0;
      border.off = { };
      shadow.off = { };
      tab-indicator.hide-when-single-tab = { };
    };
    # The top-left corner is where a thumb rests; it kept opening the overview.
    gestures.hot-corners.off = { };
  };

  xdg.configFile =
    autostart "pocket-terminal" "ghostty"
    // autostart "pocket-no-panels" "kiri-setup no-panels"
    # Plasma's notification popups live in the panel's system tray, so without
    # a panel mako shows them (low battery, Wi-Fi).
    // autostart "pocket-notifications" (lib.getExe pkgs.mako)
    # 1.5: at ~343 dpi the automatic 2.0 is too big. The panel's native 60 Hz
    # mode avoids driving it at 144 Hz on battery.
    // autostart "pocket-display" "kscreen-doctor output.eDP-1.mode.1600x2560@60 output.eDP-1.scale.1.5";

  # Started by pocket-notifications above.
  services.mako = {
    enable = true;
    # Stylix colors the notification; these set it as a trimmed print card
    # with an ink keyline, matching the bar's popups.
    settings = {
      border-radius = 0;
      border-size = 2;
      border-color = lib.mkForce press.colors.ink;
      "urgency=low".border-color = lib.mkForce press.colors.ink;
      "urgency=normal".border-color = lib.mkForce press.colors.ink;
      "urgency=critical".border-color = lib.mkForce press.colors.danger;
      padding = "10,14";
      margin = "12";
    };
  };

  # keyd turns a Super tap into F13, which Plasma reads as Tools; that opens
  # the overlay. kiri-setup frees Tools from System Settings, its default owner.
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
