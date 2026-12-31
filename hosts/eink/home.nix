{
  config,
  lib,
  pkgs,
  ...
}:
# niri and Noctalia tuned for the e-ink panel: pure white, no gaps, no offset
# plate, and always on. No output block: niri configures the monitor itself.
let
  inherit (config.lib.ditherPress) colors;

  # The scheme's off-white (#fafbfc) is worse than pure white on e-ink.
  white = pkgs.runCommand "white.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
    magick -size 64x64 xc:white "$out"
  '';
in
{
  programs = {
    foliate.enable = true;
    zathura.enable = true;

    # Stay on when idle: a page left open stays readable, and SSH sessions and
    # background jobs keep running.
    noctalia.settings = {
      idle.behavior = {
        lock.enabled = false;
        screen-off.enabled = false;
      };
      lockscreen.wallpaper = "${white}";
    };
  };

  wayland.windowManager.niri.settings = {
    # Hide the idle cursor: on e-ink it is one more thing to ghost.
    cursor.hide-after-inactive-ms = 3000;
    layout = {
      gaps = 0;
      background-color = "#ffffff";
      border.inactive-color = colors.ink;
      # E-ink renders the plate's alpha as mud. The whole block: the shared one
      # carries `on`.
      shadow = lib.mkForce { off = { }; };
    };
    spawn-at-startup = "ghostty";
    binds = {
      "Mod+N".spawn = [
        "ghostty"
        "-e"
        "nvim"
      ];
      "Mod+B".spawn = "foliate";
    };
  };
}
