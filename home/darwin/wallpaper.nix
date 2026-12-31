{ pkgs, ... }:
let
  # Same landscape wallpaper as the Linux desktops (home/linux/niri.nix).
  wallpaper = ../../assets/wallpapers/autumn-river.png;
in
{
  home = {
    packages = [ pkgs.desktoppr ];

    file.".config/wallpaper.png".source = wallpaper;

    activation.set-wallpaper = ''
      ${pkgs.desktoppr}/bin/desktoppr "$HOME/.config/wallpaper.png"
    '';
  };
}
