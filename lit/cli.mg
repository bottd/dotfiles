``attr:
title "CLI tools"
kind "tool"
layer "home/common"
``

# CLI tools

The commands that are simply expected to be on ``PATH``, none of them big enough
for a document of its own.

## Module

``nix:file="home/common/cli.nix":
{
  pkgs,
  ...
}:
{
  <<integrated>>

  <<packages>>
}
``

## Configured programs

Atuin replaces the shell's history search with its own database. ``bat`` is
``cat`` with syntax highlighting.

``nix:name=integrated:
programs = {
  atuin = {
    enable = true;
    enableZshIntegration = true;
  };
  bat.enable = true;
};
``

## Packages

The rest need no configuration: search and JSON tools, fetching and unpacking,
and a C toolchain for the things that insist on compiling something.

``nix:name=packages:
home.packages = with pkgs; [
  fd
  gcc
  gnumake
  jq
  readline
  unzip
  wget
];
``
