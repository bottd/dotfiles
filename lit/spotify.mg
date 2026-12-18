``attr:
title "Spotify"
kind "tool"
layer "home/linux"
``

# Spotify

Spotify, patched by spicetify with a handful of extensions.

``nix:file="home/linux/spicetify.nix":
{ pkgs, inputs, ... }:
let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [ inputs.spicetify-nix.homeManagerModules.default ];
  programs.spicetify = {
    enable = true;

    enabledExtensions = with spicePkgs.extensions; [
      fullAppDisplay
      shuffle
      hidePodcasts
      adblock
    ];
  };
}
``
