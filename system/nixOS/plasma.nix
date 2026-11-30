{ inputs, pkgs, ... }:
# Plasma 6 with Kiri (niri-style scrolling tiling as a KWin script + effects),
# the session greetd starts on plasma hosts. niri stays installed beside it
# (system/nixOS/niri), so flipping the host back to desktopEnvironment = "niri"
# is a one-line change. The old plasma-manager home config is in 9ea5a65^ if
# this sticks.
#
# After the first switch: log out and in once, then `kiri-mode kiri`
# (Meta+Ctrl+Shift+K). `niri2kiri ~/.config/niri/config.kdl --apply` ports
# the niri binds.
{
  imports = [ inputs.kiri.nixosModules.default ];

  services.desktopManager.plasma6.enable = true;
  environment.plasma6.excludePackages = [ pkgs.kdePackages.oxygen ];

  # Built against this system's KWin by the module, so a nixpkgs bump rebuilds it.
  programs.kiri.enable = true;
}
