{
  inputs,
  lib,
  pkgs,
  ...
}:
# Plasma 6 with Kiri (niri-style scrolling tiling as a KWin script + effects),
# the session greetd starts on plasma hosts. niri stays installed beside it
# (system/nixOS/niri), so flipping the host back to desktopEnvironment = "niri"
# is a one-line change. The old plasma-manager home config is in 9ea5a65^ if
# this sticks.
#
# Kiri mode and the niri bind import are automatic at login (home/linux/plasma.nix
# autostarts kiri-setup); Meta+Ctrl+Shift+K flips between Kiri and plain Plasma.
{
  imports = [
    inputs.kiri.nixosModules.default
    ./kiri-portrait-stack.nix
  ];

  services.desktopManager.plasma6.enable = true;
  environment.plasma6.excludePackages = [ pkgs.kdePackages.oxygen ];

  # Built against this system's KWin by the module, so a nixpkgs bump rebuilds it.
  programs.kiri.enable = true;

  # The niri module's keyd turns a Super tap into F13, which Plasma reads as
  # the Tools key — System Settings' default shortcut — so tapping Super opened
  # Settings. KWin already opens the launcher on a bare Meta tap by itself.
  # Above the niri module's plain `true`, below mkForce: the pocket, which has
  # no launcher and binds Tools to the Quickshell overlay, turns it back on.
  services.keyd.enable = lib.mkOverride 90 false;
}
