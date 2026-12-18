``attr:
title "Nix"
kind "note"
``

# Nix

Notes on nix as this flake uses it, and the module skeletons the tool documents
are built from. Nothing here is written to disk on its own: every block is a
template that another document fills in.

## What a module receives

A module is either an attribute set or a function returning one. The function
form asks for what it needs by name and ends in ``...`` to ignore the rest.

Besides the usual ``pkgs``, ``lib`` and ``config``, every module in this flake,
system or home-manager, can ask for the arguments that ``mkSpecialArgs`` in
``lib/default.nix`` builds from the host's inventory entry:

- ``inputs``: the flake inputs
- ``host``: the whole inventory entry
- ``username``, ``system``, ``hostName``, ``theme``, ``features``: picked out of
  ``host``
- ``nixpkgs-unstable``: the unstable package set for the host's system

System modules also get ``autologin``.

## Templates

A template takes the name of the block that holds the module's contents, with
its document, and wraps it. A tool document writes its options as a named block
and declares the file with one line:

``text:
<<nix:plain>>(direnv:module)
``

The body is always given as ``document:block``. The reference is expanded here,
in this document, so the document is a path from ``lit/`` and not from the
caller. A tool beside this note is just ``direnv:module``. A bundle in a
directory spells out the way down:

``text:
<<"../nix":plain>>("neovim/core":module)
``

### Bare

A module that needs nothing from its arguments can be the attribute set alone.

``nix:name=bare:params="body":
{
  <<&body&>>
}
``

### Plain

The same module written as a function that ignores its arguments. ``statix``
prefers ``_:`` to an empty ``{ ... }:`` pattern, so this is the usual form for a
module with no inputs.

``nix:name=plain:params="body":
_: {
  <<&body&>>
}
``

### Module

A module that takes one argument, in the layout ``nixfmt`` gives it.

``nix:name=module:params="arg body":
{ &arg&, ... }:
{
  <<&body&>>
}
``

## What the templates can't do yet

mweb splits a reference's arguments on commas, so one argument can't carry
``pkgs, config``. A module that takes more than one argument writes its own
header for now, as [Zsh](zsh.mg) does.

A file ported from before the templates keeps its header when the header differs
from the template's, because a port has to reproduce the file byte for byte.
[Git](git.mg) and [Starship](starship.mg) open with ``{ pkgs, ... }: {`` on a single
line, so they stay hand-written until that line is changed on purpose.
