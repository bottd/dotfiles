{ lib, theme, ... }:
{
  # `rebuild --dark`/`--light` flips macOS live, and apps that follow the system
  # (Rex included) go with it. nix-darwin's AppleInterfaceStyle needs a logout
  # and can't go back to light; System Events needs an Automation prompt.
  # SkyLight is private API, so failure only warns.
  home.activation.setAppearance = lib.hm.dag.entryAfter [ "setDarwinDefaults" ] ''
    run /usr/bin/osascript -l JavaScript ${./set-appearance.js} ${theme.appearance} \
      || warnEcho "Could not switch macOS to ${theme.appearance} mode"
  '';
}
