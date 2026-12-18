``attr:
title "Stylix"
kind "tool"
layer "lib"
layer "system/common"
layer "home/common"
layer "home/linux"
``

# Stylix

Stylix themes everything from one base16 scheme. A host's inventory entry names
a scheme, and each build of the host has an appearance, ``light`` or ``dark``.

## Schemes

Turns a scheme name and an appearance into what stylix wants. Melange is
written out here, both polarities. Anything else is looked up in
``base16-schemes``, and ``primer`` has a file per appearance. It is a plain
function, not a module, because the standalone ``sh`` profile and the packages
output use it as well.

``nix:file="lib/stylixScheme.nix":
{
  pkgs,
  appearance,
  scheme,
}:
let
  melange = {
    dark = {
      base00 = "292522";
      base01 = "34302C";
      base02 = "403A36";
      base03 = "867462";
      base04 = "C1A78E";
      base05 = "ECE1D7";
      base06 = "F1E9E1";
      base07 = "F7F1EB";
      base08 = "D47766";
      base09 = "E49B5D";
      base0A = "EBC06D";
      base0B = "85B695";
      base0C = "89B3B6";
      base0D = "A3A9CE";
      base0E = "CF9BC2";
      base0F = "BD8183";
    };
    light = {
      base00 = "F1F1F1";
      base01 = "E9E1DB";
      base02 = "D9D3CE";
      base03 = "A98A78";
      base04 = "7D6658";
      base05 = "54433A";
      base06 = "3E2F28";
      base07 = "2A1F1A";
      base08 = "BF0021";
      base09 = "BC5C00";
      base0A = "A06D00";
      base0B = "3A684A";
      base0C = "3D6568";
      base0D = "465AA4";
      base0E = "904180";
      base0F = "C77B8B";
    };
  };

  schemeName = if scheme == "primer" then "primer-${appearance}" else scheme;
in
{
  base16Scheme =
    if scheme == "melange" then
      melange.${appearance}
    else
      "${pkgs.base16-schemes}/share/themes/${schemeName}.yaml";
  polarity = appearance;
}
``

## System

No wallpaper, Inter for interface text, and MonoLisa for anything monospace.

``nix:file="system/common/stylix.nix":
{ theme, pkgs, ... }:
let
  inherit
    (import ../../lib/stylixScheme.nix {
      inherit pkgs;
      inherit (theme) appearance scheme;
    })
    base16Scheme
    polarity
    ;
in
{
  stylix = {
    enable = true;
    inherit base16Scheme polarity;
    image = null;

    fonts = {
      sansSerif = {
        name = "Inter";
        package = pkgs.inter;
      };
      monospace = {
        name = "MonoLisa Nerd Font";
        # MonoLisa itself is a commercial font installed outside Nix, so `name`
        # resolves against the system fontconfig. `package` only feeds
        # fonts.packages, so on Linux use it to ship the Nerd Font glyphs —
        # otherwise the bar's icons fall back to DejaVu and render as tofu.
        # (On darwin the glyphs are installed outside Nix too, hence the no-op.)
        package =
          if pkgs.stdenv.hostPlatform.isDarwin then pkgs.emptyDirectory else pkgs.nerd-fonts.symbols-only;
      };
      sizes.terminal = theme.baseFontSize;
    };
  };
}
``

## Home

The cursor and the GTK target only make sense on a Linux desktop. The
fontconfig rule makes "MonoLisa Nerd Font", the name stylix hands out, resolve
to the real MonoLisa with the Nerd Font symbols behind it.

``nix:file="home/common/stylix.nix":
{
  lib,
  pkgs,
  features,
  ...
}:
let
  desktop = features.desktopEnvironment != null;
  inherit (pkgs.stdenv.hostPlatform) isLinux;
in
{
  stylix = {
    # stylix only applies the cursor on Linux, but its x11 target still flips
    # home.pointerCursor.x11 on when one is set, leaving darwin with a nameless
    # pointerCursor that fails eval.
    cursor = lib.mkIf (isLinux && desktop) {
      name = lib.mkDefault "Bibata-Modern-Classic";
      package = lib.mkDefault pkgs.bibata-cursors;
      size = lib.mkDefault 24;
    };

    targets.gtk.enable = isLinux && desktop;
  };

  fonts.fontconfig.configFile.monolisa-nerd-font = lib.mkIf (isLinux && desktop) {
    enable = true;
    priority = 60;
    text = ''
      <?xml version="1.0"?>
      <!DOCTYPE fontconfig SYSTEM "fonts.dtd">
      <fontconfig>
        <match target="pattern">
          <test name="family" compare="eq" qual="any">
            <string>MonoLisa Nerd Font</string>
          </test>
          <edit name="family" mode="prepend" binding="strong">
            <string>MonoLisa Variable</string>
            <string>Symbols Nerd Font Mono</string>
          </edit>
        </match>
      </fontconfig>
    '';
  };

}
``

GTK 4 and libadwaita applications follow a separate preference, set to match
the appearance.

``nix:file="home/linux/theme.nix":
{ lib, theme, ... }:
{
  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = lib.mkForce (if theme.appearance == "light" then "prefer-light" else "prefer-dark");
  };
}
``
