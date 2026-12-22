{
  config,
  lib,
  pkgs,
  ...
}:
# Plasma + Kiri (system/nixOS/plasma.nix). kiri-setup (scripts/kiri-setup.janet)
# starts Kiri mode on the first login and imports the binds and theme from
# ./kiri.nix on every login, pins the keys of the command shortcuts below, and
# sets the wallpaper; Meta+Ctrl+Shift+K still flips to plain Plasma and back.
let
  inherit (config.plasma) wallpaper;

  # A program to start at login.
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

  # A program bind as a KDE command shortcut; kiri-setup pins its key.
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
  options.plasma.wallpaper = {
    landscape = lib.mkOption {
      type = lib.types.path;
      default = ../../assets/wallpapers/autumn-river.png;
      description = "Wallpaper for screens wider than tall.";
    };
    portrait = lib.mkOption {
      type = lib.types.path;
      default = ../../assets/wallpapers/autumn-river-portrait.png;
      description = "Wallpaper for screens taller than wide (desktop's DP-3).";
    };
  };

  config = {
    # For hosts to add their own.
    lib.plasma = { inherit autostart bind; };

    # Terminal=true desktop entries use the configured terminal.
    home.packages = [ pkgs.xdg-terminal-exec ];

    xdg.dataFile =
      bind "terminal" "ghostty" "Meta+Return"
      // bind "lock" "loginctl lock-session" "Meta+Alt+L"
      # The journal quick terminal (./journal.nix).
      // bind "journal" (lib.concatStringsSep " " config.lib.journal.toggle) "Alt+J";

    # Plasma's kde-gtk-config rewrites ~/.gtkrc-2.0 in place, turning stylix's
    # symlink into a plain file that then blocks home-manager activation.
    gtk.gtk2.force = true;

    xdg.configFile = autostart "kiri-setup" "kiri-setup ${config.kiri.configFile} ${wallpaper.landscape} ${wallpaper.portrait}";
  };
}
