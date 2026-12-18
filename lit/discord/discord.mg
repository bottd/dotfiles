``attr:
title "Discord"
kind "tool"
layer "home/linux"
``

# Discord

Discord, through the Equibop client. This document is the module. How it is
made to look like the rest of the desktop is in [Theme](theme.mg).

## Module

``nix:file="home/linux/equibop/default.nix":
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.lib.stylix) colors;

  scripts = import ../../../scripts { inherit pkgs; };

  # Equibop derives splash transparency by replacing rgb() with rgba().
  toRgb =
    name: "rgb(${colors."${name}-rgb-r"}, ${colors."${name}-rgb-g"}, ${colors."${name}-rgb-b"})";
in
{
  home.packages = [ pkgs.equibop ];

  xdg = {
    configFile = {
      <<settings>>

      <<quick-css>>
    };

    <<desktop-entry>>
  };
}
``

## Settings

Equibop asks its first-run questions again whenever it can't save the answers,
and a settings file in the store can't be saved to. So the answers are pinned
here.

``nix:name=settings:
# Store-backed settings cannot persist wizard answers, so pin them here.
# Window state is saved separately in state.json.
"equibop/settings.json".text = builtins.toJSON {
  autostart = true;
  minimizeToTray = false;
  discordBranch = "stable";
  arRPC = false;
  splashColor = toRgb "base05";
  splashBackground = toRgb "base00";
  spellCheckLanguages = [
    "en-US"
    "en"
  ];
  tray = true;
  trayColor = "";
  trayMainOverride = false;
};
``

## Stylesheet

Equibop loads one custom stylesheet. It is put together at build time from four
parts, in order: the theme stylix generates for Vencord, the neutral ramp the
script in [Ramp](ramp.mg) prints for this scheme, and the two hand-written
files in [Theme](theme.mg).

``nix:name=quick-css:
# Build-time concatenation avoids IFD; semantic overrides follow the ramp.
"equibop/settings/quickCss.css".source =
  pkgs.runCommand "equibop-quickcss.css"
    {
      themeBody = config.stylix.targets.vencord.themeBody;
      passAsFile = [ "themeBody" ];
    }
    ''
      cat "$themeBodyPath" > $out
      ${lib.getExe scripts.discord-ramp} ${colors.base00} ${config.stylix.polarity} >> $out
      cat ${./tokens.css} >> $out
      cat ${./layout.css} >> $out
    '';
``

## Launcher entry

The launcher finds it as Discord, which is the name anyone would type.

``nix:name=desktop-entry:
desktopEntries.discord = {
  name = "Discord";
  genericName = "Internet Messenger";
  exec = "equibop %U";
  icon = "discord";
  categories = [
    "Network"
    "InstantMessaging"
    "Chat"
  ];
  type = "Application";
};
``
