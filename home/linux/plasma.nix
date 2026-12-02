{ config, ... }:
# Plasma + Kiri (system/nixOS/plasma.nix). kiri-setup (scripts/kiri-setup.janet)
# starts Kiri mode on the first login and imports the niri binds and theme on
# every login; Meta+Ctrl+Shift+K still flips to plain Plasma and back.
let
  # The niri program binds that make sense under Plasma, as KDE command
  # shortcuts. niri2kiri's own spawn import is off: the rest call Quickshell
  # or swaylock, which don't run here.
  bind = name: exec: key: {
    "applications/kiri-bind-${name}.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=${exec}
      Exec=${exec}
      NoDisplay=true
      StartupNotify=false
      X-KDE-GlobalAccel-CommandShortcut=true
      X-KDE-Shortcuts=${key}
    '';
  };
in
{
  xdg.dataFile =
    bind "terminal" "ghostty" "Meta+Return" // bind "lock" "loginctl lock-session" "Meta+Alt+L";

  # Plasma's kde-gtk-config rewrites ~/.gtkrc-2.0 in place, turning stylix's
  # symlink into a plain file that then blocks home-manager activation.
  gtk.gtk2.force = true;

  xdg.configFile."autostart/kiri-setup.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Kiri setup
    Exec=kiri-setup ${config.xdg.configHome}/niri/config.kdl
    NoDisplay=true
    OnlyShowIn=KDE;
  '';
}
