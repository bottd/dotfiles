{ config, pkgs, ... }:
# The pocket's login screen: SDDM's Breeze greeter, big and bare. nixos-hardware
# sets the X server to the panel's real ~343 dpi, and Qt's automatic scaling
# from that is not predictable on X11. So it is turned off and the greeter is
# scaled 3× by hand: 2560×1600 becomes about 853×533, and the login form and
# clock fill the screen. Fonts stay at 96 dpi, so they get the 3× once, not
# twice.
let
  inherit (config.lib.stylix) colors;
in
{
  services.displayManager.sddm = {
    # Breeze is Plasma's theme. Only the greeter and the QML modules it imports
    # are here, not a Plasma session.
    package = pkgs.kdePackages.sddm;
    theme = "breeze";
    extraPackages = with pkgs.kdePackages; [
      breeze-icons
      kirigami
      libplasma
      plasma-workspace
      plasma5support
      qtsvg
      qtvirtualkeyboard
    ];
    enableHidpi = false;
    settings = {
      General.GreeterEnvironment = "QT_SCALE_FACTOR=3,QT_FONT_DPI=96";
      # X cursors don't follow QT_SCALE_FACTOR.
      Theme.CursorSize = 72;
    };
  };

  # Breeze reads theme.conf.user beside its theme.conf; it merges into the
  # theme's folder in /run/current-system/sw. No wallpaper: a flat ink field
  # (Breeze draws its text in white).
  environment.systemPackages = [
    (pkgs.runCommand "sddm-theme-breeze" { } ''
      mkdir -p "$out/share/sddm/themes/breeze"
      ln -s ${pkgs.kdePackages.plasma-desktop}/share/sddm/themes/breeze/* "$out/share/sddm/themes/breeze/"
    '')
    (pkgs.writeTextDir "share/sddm/themes/breeze/theme.conf.user" ''
      [General]
      type=color
      color=#${colors.base07}
      background=
      showlogo=hidden
      showClock=true
    '')
  ];
}
