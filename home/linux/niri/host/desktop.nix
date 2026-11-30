# niri config for the desktop. Monitor layout mirrors the old KDE setup
# (via kscreen-doctor):
#   DP-1  2560x1440 landscape, main
#   DP-3  rotated 270° portrait panel to its right (logical 1440x2560)
# If a monitor comes up upside-down, swap rotation 270 <-> 90.
{ pkgs, ... }:
let
  wallpaper = ../../../../assets/wallpapers/autumn-river.png;
  portraitWallpaper = ../../../../assets/wallpapers/autumn-river-portrait.png;
in
{
  programs.niri.settings = {
    outputs = {
      # Pinned to 144: the preferred mode is the 170 Hz overclock, and both
      # 170 and 165 tear in every app (same pin as home/linux/mango.nix).
      "DP-1" = {
        mode = {
          width = 2560;
          height = 1440;
          refresh = 143.912;
        };
        scale = 1.0;
        position = {
          x = 0;
          y = 282;
        };
      };

      # Portrait output; niri-layout (scripts/) drives its vertical layout.
      "DP-3" = {
        mode = {
          width = 2560;
          height = 1440;
        };
        scale = 1.0;
        transform.rotation = 270;
        position = {
          x = 2560;
          y = 0;
        };
      };
    };
  };

  systemd.user.services.swaybg = {
    Unit = {
      Description = "Niri wallpaper";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      # Plasma starts graphical-session.target too; it draws its own wallpaper.
      ConditionEnvironment = "!XDG_CURRENT_DESKTOP=KDE";
    };
    Service = {
      ExecStart = "${pkgs.swaybg}/bin/swaybg -i ${wallpaper} -m fill -o DP-3 -i ${portraitWallpaper} -m fill";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
