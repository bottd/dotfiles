{ features, lib, ... }:
{
  imports = [
    ./theme.nix
  ]
  ++ lib.optionals features.desktopApps [
    ./desktop.nix
    ./equibop
    ./mpv
    ./spicetify.nix
    ./tailscale.nix
  ]
  ++ lib.optionals features.gaming [
    ./games
  ]
  ++ lib.optionals (features.desktopEnvironment != null) [
    ./journal.nix
    ./niri
  ]
  ++ lib.optional (features.desktopEnvironment == "plasma") ./plasma.nix;

  # Not behind desktopApps: every host sets default applications (the browser
  # at least), and without `enable` they are silently never written.
  xdg = {
    mimeApps.enable = true;
    configFile."mimeapps.list".force = true;
  };
}
