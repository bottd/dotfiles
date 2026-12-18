``attr:
title "Zsh"
kind "tool"
layer "home/common"
``

# Zsh

The shell itself, plus two things it does at startup. The prompt and directory
jumping are their own tools: [Starship](starship.mg) and [Zoxide](zoxide.mg).

## Module

Autosuggestions take their colour from the stylix palette, so the ghost text
follows the light and dark variants instead of a hard-coded grey. ``base04`` is the
base16 slot for muted foreground.

``nix:file="home/common/zsh.nix":
{ pkgs, config, ... }:
{
  home.packages = with pkgs; [
    fastfetch
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion = {
      enable = true;
      highlight = "fg=#${config.lib.stylix.colors.base04}";
    };
    syntaxHighlighting.enable = true;
    initContent = ''
      <<#:Startup>>
    '';
  };
}
``

## Startup

Secrets stay out of the repo. Each machine can keep tokens in
``~/.config/zsh/secrets.zsh``, which is sourced if it exists and is never written by
home-manager.

``sh:name=secrets:
if [ -f "$HOME/.config/zsh/secrets.zsh" ]; then
  source "$HOME/.config/zsh/secrets.zsh"
fi
``

``fastfetch`` runs only in interactive shells. Without the guard it would print
into every ``zsh -c`` that scripts and editors spawn.

``sh:name=greeting:
if [[ $- == *i* ]]; then
  fastfetch
fi
``
