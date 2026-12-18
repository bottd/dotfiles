``attr:
title "Claude Code"
kind "bundle"
tool "ai"
layer "home/desktop"
``

# Claude Code

## Module

``nix:file="home/desktop/ai/claude/default.nix":
{
  config,
  inputs,
  lib,
  pkgs,
  system,
  ...
}:
let
  json = pkgs.formats.json { };
in
{
  <<option>>

  config = {
    <<package>>

    home = {
      <<settings>>

      <<alias>>
    };

    <<ignores>>
  };
}
``

``nix:name=package:
# Only for the package and `plugins`. Its `settings` option stays unset so
# settings.json below remains ours.
programs.claude-code = {
  enable = true;
  package = inputs.claude-code.packages.${system}.default;
};
``

## Settings

``settings.json`` is a file in this repository that Claude Code itself writes to,
so it is linked out of the store and left out of the literate documents. A host
that needs something different sets ``claude.extraSettings``, at the cost the
option describes.

``nix:name=option:
options.claude.extraSettings = lib.mkOption {
  inherit (json) type;
  default = { };
  description = ''
    Settings merged over settings.json. Setting any replaces the live
    symlink with a generated file, so repo edits then need a rebuild.
  '';
};
``

``nix:name=settings:
file = {
  ".claude/settings.json".source =
    if config.claude.extraSettings == { } then
      config.lib.meta.createSymlink "home/desktop/ai/claude/settings.json"
    else
      json.generate "claude-settings.json" (
        lib.recursiveUpdate (lib.importJSON ./settings.json) config.claude.extraSettings
      );
};
``

## Conveniences

``claudepb`` starts a session with the clipboard as the prompt.

``nix:name=alias:
shellAliases = {
  claudepb =
    if pkgs.stdenv.hostPlatform.isDarwin then ''claude "$(pbpaste)"'' else ''claude "$(wl-paste)"'';
};
``

Files the agents leave in a project are ignored globally. The list is added to
the one in [Git](../git.mg).

``nix:name=ignores:
programs.git.ignores = [
  ".claude/settings.local.json"
  "CLAUDE.local.md"
  ".impeccable"
  "DESIGN.md"
];
``
