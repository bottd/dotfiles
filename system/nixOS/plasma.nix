{
  features,
  inputs,
  lib,
  pkgs,
  ...
}:
# Plasma 6 with Kiri (scrolling tiling as a KWin script + effects),
# the session every Linux desktop logs into (greetd autologin on desktop and
# eink, SDDM on the pocket).
#
# Kiri mode and the bind import are automatic at login (home/linux/plasma.nix
# autostarts kiri-setup); Meta+Ctrl+Shift+K flips between Kiri and plain Plasma.
{
  imports = [
    inputs.kiri.nixosModules.default
    ./kiri-portrait-stack.nix
  ];

  environment.plasma6.excludePackages = [ pkgs.kdePackages.oxygen ];

  # Built against this system's KWin by the module, so a nixpkgs bump rebuilds it.
  programs.kiri.enable = true;

  # KWin's half of features.animations = false; home/linux/kiri.nix has Kiri's.
  # [$i] locks a key, so nothing already in ~/.config can override it.
  environment.etc = lib.mkIf (!features.animations) {
    "xdg/kdeglobals".text = ''
      [KDE]
      AnimationDurationFactor[$i]=0
    '';
    "xdg/kwinrc".text = ''
      [Plugins]
      blurEnabled[$i]=false
    '';
  };

  services.desktopManager.plasma6.enable = true;
}
