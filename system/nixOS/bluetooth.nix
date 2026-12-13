{ features, lib, ... }:
{
  hardware.bluetooth.enable = true;

  # Bluetooth tray applet + manager. GUI hosts only — headless hosts have no
  # session to show the applet. Plasma brings its own (system/nixOS/plasma.nix).
  services.blueman.enable = lib.mkDefault features.desktopApps;
}
