{ pkgs, ... }:
# Heavy production apps: large or built locally, so they live on the desktop
# only and the smaller machines rebuild quickly.
{
  imports = [
    ../../home/desktop/emacs.nix
    ../../home/linux/tresorit.nix
    ./obs.nix
  ];

  home.packages = with pkgs; [
    flashprint
    kdePackages.kdenlive
    glaxnimate
    inkscape
    krita
    libreoffice
    losslesscut-bin
    openscad
    # not in nixpkgs and upstream ships no flake, so it's packaged locally
    (callPackage ./icy-draw { })
    pablodraw
  ];

  niri.wallpapers."DP-3" = ../../assets/wallpapers/autumn-river-portrait.png;

  wayland.windowManager.niri.settings = {
    # scripts/niri-layout.janet: up to three windows share the screen evenly,
    # side by side on DP-1 and stacked on DP-3.
    spawn-at-startup = "niri-layout";

    _children = [
      # Pinned to 144: the preferred mode is the 170 Hz overclock, and both
      # 170 and 165 tear in every app.
      {
        output = {
          _args = [ "DP-1" ];
          mode = "2560x1440@143.912";
          scale = 1.0;
          position._props = {
            x = 0;
            y = 282;
          };
        };
      }
      # Portrait, to the right of DP-1. If it comes up upside down, use 90.
      {
        output = {
          _args = [ "DP-3" ];
          mode = "2560x1440";
          scale = 1.0;
          transform = "270";
          # Windows stack downwards and scroll vertically; "column width" is
          # the height here.
          layout.main-axis = "vertical";
          position._props = {
            x = 2560;
            y = 0;
          };
        };
      }
    ];
  };

  xdg.mimeApps.defaultApplications = {
    "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = "writer.desktop";
    "application/msword" = "writer.desktop";
    "application/vnd.oasis.opendocument.text" = "writer.desktop";
    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = "calc.desktop";
    "application/vnd.ms-excel" = "calc.desktop";
    "application/vnd.oasis.opendocument.spreadsheet" = "calc.desktop";
    "text/csv" = "calc.desktop";
    "application/vnd.openxmlformats-officedocument.presentationml.presentation" = "impress.desktop";
    "application/vnd.ms-powerpoint" = "impress.desktop";
    "application/vnd.oasis.opendocument.presentation" = "impress.desktop";
  };
}
