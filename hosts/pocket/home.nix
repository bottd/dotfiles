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
    // autostart "pocket-display" "kscreen-doctor output.eDP-1.mode.1600x2560@60 output.eDP-1.scale.1.5";
}
