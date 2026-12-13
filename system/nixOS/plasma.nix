{
  inputs,
  lib,
  pkgs,
  ...
}:
# Plasma 6 with Kiri (niri-style scrolling tiling as a KWin script + effects),
# the session plasma hosts log into (greetd autologin on desktop, SDDM on the
# pocket). niri stays installed beside it (system/nixOS/niri), so flipping the
# host back to desktopEnvironment = "niri" is a one-line change. The old
# plasma-manager home config is in 9ea5a65^ if this sticks.
#
# Kiri mode and the niri bind import are automatic at login (home/linux/plasma.nix
# autostarts kiri-setup); Meta+Ctrl+Shift+K flips between Kiri and plain Plasma.
{
  imports = [
    inputs.kiri.nixosModules.default
    ./kiri-portrait-stack.nix
  ];

  environment.plasma6.excludePackages = [ pkgs.kdePackages.oxygen ];

  # Built against this system's KWin by the module, so a nixpkgs bump rebuilds it.
  programs.kiri.enable = true;

  services = {
    desktopManager.plasma6.enable = true;

    # Plasma's Bluedevil already covers what blueman does (system/nixOS/bluetooth.nix).
    blueman.enable = false;

    # The niri module's keyd turns a Super tap into F13, which Plasma reads as
    # the Tools key — System Settings' default shortcut — so tapping Super opened
    # Settings. KWin already opens the launcher on a bare Meta tap by itself.
    # Above the niri module's plain `true`, below mkForce: the pocket, which has
    # no launcher and binds Tools to the Quickshell overlay, turns it back on.
    keyd.enable = lib.mkOverride 90 false;
  };
}
