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

      font-family = lib.mkForce "MonoLisa Variable";
      font-family-bold = "MonoLisa Variable Regular Bold";
      font-family-italic = "MonoLisa Variable Italic Italic";
      font-family-bold-italic = "MonoLisa Variable Italic Bold Italic";
      font-feature = "ss02";

      mouse-hide-while-typing = true;

      quit-after-last-window-closed = true;

      shell-integration = "none";

      background-opacity = 1.0;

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

      # The pocket's Ghostty is a bare full-screen pane under Kiri: no GTK
      # header bar on top of it.
      gtk-titlebar = hostName != "pocket";

      keybind = "alt+enter=unbind";
    };
  };
}
