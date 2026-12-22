{ inputs, pkgs, ... }:
{
  imports = [
    inputs.mac-app-util.homeManagerModules.default
    ./appearance.nix
    ./karabiner
    ./libiconv.nix
    ./rex
    ./sign-apps.nix
    ./tailscale.nix
    ./wallpaper.nix
  ];

  home.packages = with pkgs; [
    cocoapods
    xcodes
  ];
}
