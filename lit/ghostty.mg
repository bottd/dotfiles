``attr:
title "Ghostty"
kind "tool"
layer "home/common"
``

# Ghostty

The terminal on Linux. The macbook uses Rex instead, so the module is imported
everywhere and switches itself on by platform. When [Zellij](zellij.mg) is
enabled it is the command a new window runs.

## Module

``nix:file="home/common/ghostty.nix":
{
  config,
  lib,
  pkgs,
  hostName,
  ...
}:
let
  press = config.lib.ditherPress;
in
{
  programs.ghostty = {
    # Linux only; the macbook uses Rex (home/darwin/rex).
    enable = pkgs.stdenv.hostPlatform.isLinux;
    settings = {
      command = lib.mkIf config.programs.zellij.enable (lib.getExe config.programs.zellij.package);
      desktop-notifications = false;

      <<fonts>>

      mouse-hide-while-typing = true;

      quit-after-last-window-closed = true;

      shell-integration = "none";

      background-opacity = 1.0;

      <<press>>

      # The pocket's Ghostty is a bare full-screen pane under Kiri: no GTK
      # header bar on top of it.
      gtk-titlebar = hostName != "pocket";

      keybind = "alt+enter=unbind";
    };
  };
}
``

## Fonts

MonoLisa is a variable font, and each style is named explicitly. ``mkForce``
wins over the family stylix sets.

``nix:name=fonts:
font-family = lib.mkForce "MonoLisa Variable";
font-family-bold = "MonoLisa Variable Regular Bold";
font-family-italic = "MonoLisa Variable Italic Italic";
font-family-bold-italic = "MonoLisa Variable Italic Bold Italic";
font-feature = "ss02";
``

## Dither Press

The colours come from [Dither Press](dither-press.mg). The e-ink host has no
accent to show, so its cursor is ink.

``nix:name=press:
# Dither Press: the cursor is the accent plate, and the grid sits inside
# a narrow print margin instead of running to the trim.
cursor-style = "block";
cursor-style-blink = false;
cursor-color = if hostName == "eink" then press.colors.ink else press.colors.plate;
cursor-text = press.colors.paper;
window-padding-x = 8;
window-padding-y = 6;
window-padding-balance = true;
window-padding-color = "extend";
``
