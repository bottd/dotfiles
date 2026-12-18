``attr:
title "Dither Press"
kind "tool"
layer "home/common"
layer "outputs"
``

# Dither Press

The desktop's visual style: ink keylines, an accent plate printed off-register,
square trims, and dither only at the seams. This is where the style is turned
into values. It reads the [Stylix](stylix.mg) palette once and exposes roles and
sizes as ``config.lib.ditherPress``, so every surface that draws the style maps
base16 slots the same way. [Ghostty](ghostty.mg) and [Glide](glide/glide.mg) read
it, and so does the Quickshell bar.

## Module

``nix:file="home/common/dither-press.nix":
# Dither Press tokens (DESIGN.md), resolved from Stylix once so every surface
# that draws the style — Quickshell's Theme.qml, Glide's chrome and new tab
# page — maps base16 slots to roles and sizes the same way.
{ config, lib, ... }:
let
  inherit (config.lib.stylix) colors;

  # Every size derives from the shell's base fontSize so the eink host (base
  # 20) scales instead of overflowing a layout tuned for 12. Comments give the
  # value at 12.
  fontSize = config.stylix.fonts.sizes.terminal;
  round = x: builtins.floor (x + 0.5);
  hairline = lib.max 2 (round (fontSize / 6.0));
  pressOffset = lib.max 3 (round (fontSize / 4.0));
  press = config.lib.ditherPress;
  px = n: "${toString n}px";
in
{
  lib.ditherPress = {
    <<colors>>

    font = config.stylix.fonts.monospace.name;

    <<sizes>>

    <<tokens>>
  };
}
``

## Colours

Roles, not slots: a surface asks for ``ink`` or ``plate`` and never for
``base07``.

``nix:name=colors:
colors = lib.mapAttrs (_: slot: "#${colors.${slot}}") {
  paper = "base00";
  surface = "base01";
  hover = "base02";
  # Resting rules and borders; also the pressed fill.
  rule = "base03";
  # base04 is base16's muted-foreground slot in both polarities. base06,
  # which an older dark mapping used, isn't defined by melange (see
  # lib/stylixScheme.nix) and landed 1.07:1 against ink, so "muted" text
  # rendered at primary emphasis. base04 is a real step down: 2.04:1 dark,
  # 2.99:1 light.
  muted = "base04";
  ink = "base07";
  plate = "base09";
  danger = "base08";
  # base16's green and yellow. Blue and rose (base0D/base0F), which an
  # older light mapping used, read "connected" as informational and put
  # warning closer in hue to danger than to caution, at 2.80:1 on paper.
  positive = "base0B";
  warning = "base0A";
};
``

## Sizes

``nix:name=sizes:
sizes = {
  font = fontSize; # 12
  heading = round (fontSize * 1.4); # 17
  caption = fontSize - 2; # 10
  rule = hairline; # 2
  plateOffset = hairline; # 2
  inherit pressOffset; # 3
  panelOffset = pressOffset * 2; # 6
  gap = fontSize; # 12
  # Tight spacing inside a row or tag.
  halfGap = round (fontSize / 2.0); # 6
  inset = round (fontSize * 1.5); # 18
  # A list row's icon tile.
  tile = fontSize * 2; # 24
  # The halftone band where paper breaks up into what's behind it.
  seam = round (fontSize / 2.0); # 6
  seamCell = 2;
};
``

## Tokens

``nix:name=tokens:
# The web's view of the above: CSS custom properties, keyed without their
# `--press-` prefix. Glide's chrome and new tab read them as a stylesheet;
# drake.bot serves them as per-host palettes (outputs/press-palettes.nix).
tokens = {
  inherit (press.colors)
    paper
    surface
    hover
    rule
    muted
    ink
    plate
    danger
    ;
  font = builtins.toJSON press.font;
  font-size = px press.sizes.font;
  heading-size = px press.sizes.heading;
  caption-size = px press.sizes.caption;
  rule-width = px press.sizes.rule;
  plate-offset = px press.sizes.plateOffset;
  offset = px press.sizes.pressOffset;
  panel-offset = px press.sizes.panelOffset;
  gap = px press.sizes.gap;
  half-gap = px press.sizes.halfGap;
  inset = px press.sizes.inset;
  tile-size = px press.sizes.tile;
  seam-height = px press.sizes.seam;
  seam-cell = px press.sizes.seamCell;
};
``

## Palettes for the web

The tokens for every host and appearance that runs Glide, as a flake output.

``nix:file="outputs/press-palettes.nix":
# Dither Press tokens (home/common/dither-press.nix) for every Glide host and
# appearance, keyed by variant name: `desktop-light`, `macbook-dark`, …. Loge
# hands them to drake.bot, which Glide's new tab opens with `?palette=<variant>`
# so the page matches the machine it's on.
{ inputs, self, ... }:
let
  inherit (inputs.nixpkgs) lib;
  inherit (import ../lib { inherit inputs; }) inventory;

  home =
    host: variant:
    if host.format == "nixos" then
      self.nixosConfigurations.${variant}.config.home-manager.users.${host.username}
    else if host.format == "darwin" then
      self.darwinConfigurations.${variant}.config.home-manager.users.${host.username}
    else
      self.homeConfigurations.${variant}.config;
in
{
  flake.pressPalettes = lib.listToAttrs (
    lib.concatMap (
      host:
      lib.concatMap (
        appearance:
        let
          variant = "${host.hostName}-${appearance}";
          config = home host variant;
        in
        lib.optional (config.programs.glide-browser.enable or false) (
          lib.nameValuePair variant config.lib.ditherPress.tokens
        )
      ) host.appearances
    ) (builtins.attrValues inventory)
  );
}
``
