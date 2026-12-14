{ config, lib, ... }:
# Plasma + Kiri (system/nixOS/plasma.nix). kiri-setup (scripts/kiri-setup.janet)
# starts Kiri mode on the first login and imports the niri binds and theme on
# every login, pins the keys of the command shortcuts below, and sets the
# wallpaper; Meta+Ctrl+Shift+K still flips to plain Plasma and back.
let
  wallpaper = ../../assets/wallpapers/autumn-river.png;
  portraitWallpaper = ../../assets/wallpapers/autumn-river-portrait.png;

  # The niri program binds that make sense under Plasma, as KDE command
  # shortcuts. niri2kiri's own spawn import is off: the rest call swaylock,
  # which doesn't run here, or Quickshell, which only the pocket runs under
  # Plasma (hosts/pocket/home.nix binds its overlay itself).
  bind = name: exec: key: {
    "applications/kiri-bind-${name}.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=kiri-bind ${name}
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
    bind "terminal" "ghostty" "Meta+Return"
    // bind "lock" "loginctl lock-session" "Meta+Alt+L"
    # The journal quick terminal (./journal.nix).
    // bind "journal" (lib.concatStringsSep " " config.lib.journal.toggle) "Meta+J";

  # Plasma's kde-gtk-config rewrites ~/.gtkrc-2.0 in place, turning stylix's
  # symlink into a plain file that then blocks home-manager activation.
  gtk.gtk2.force = true;

  # Same images swaybg draws under niri (home/linux/niri/host/desktop.nix);
  # kiri-setup puts the portrait one on any screen taller than wide (DP-3).
  xdg.configFile."autostart/kiri-setup.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Kiri setup
    Exec=kiri-setup ${config.xdg.configHome}/niri/config.kdl ${wallpaper} ${portraitWallpaper}
    NoDisplay=true
    OnlyShowIn=KDE;
  '';
}
