``attr:
title "Steam"
kind "tool"
layer "home/linux"
``

# Steam

The user's side of Steam on Linux hosts with the ``gaming`` feature. The two
game documents beside this one, [Counter-Strike](counter-strike.mg) and
[Deadlock](deadlock.mg), are imported from here.

## Imports

``steam-config-nix`` is what lets Steam's own configuration, and a game's launch
options, be declared.

``nix:file="home/linux/games/default.nix":
{ inputs, ... }:
{
  imports = with inputs; [
    ./counter-strike.nix
    ./deadlock.nix
    ./steam.nix
    steam-config-nix.homeModules.default
  ];
}
``

## Module

MangoHud is installed but not session-wide: a game opts in, and
``Shift_R+F12`` shows or hides it.

``nix:file="home/linux/games/steam.nix":
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    chiaki-ng
    gamescope
  ];

  # Changes to Steam's own config are written the next time Steam is closed.
  programs.steam.config.enable = true;

  stylix.targets.mangohud.enable = true;

  programs.mangohud = {
    enable = true;
    enableSessionWide = false;
    settings = {
      legacy_layout = false;
      gpu_stats = true;
      gpu_temp = true;
      gpu_mem_temp = false;
      gpu_load_change = false;
      gpu_load_value = "50,90";
      gpu_text = "GPU";
      cpu_stats = true;
      cpu_temp = true;
      cpu_load_change = false;
      core_load_change = false;
      cpu_load_value = "50,90";
      cpu_text = "CPU";
      vram = false;
      ram = false;
      fps = true;
      frame_timing = 1;
      position = "top-left";
      round_corners = 10;
      toggle_hud = "Shift_R+F12";
      toggle_fps_limit = "Shift_L+F1";
    };
  };
}
``
