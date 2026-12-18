``attr:
title "Starship"
kind "tool"
layer "home/common"
``

# Starship

Starship draws the prompt for [Zsh](zsh.mg) and bash. It is styled as part of
the Dither Press look, so its colours come from the stylix palette and follow
the light and dark variants.

## Module

The stylix target gives starship a palette in which the base16 slots are colour
names. That is why most styles below can say ``base07`` directly.

``nix:file="home/common/starship/default.nix":
{ config, ... }: {
  stylix.targets.starship.enable = true;

  # Dither Press prompt: the directory is set as an ink slug whose edges break
  # up into halftone like the bar's top seam, the caret carries the accent
  # plate (paper text on base09 is only ~4:1 in the light variant, so the slug
  # stays ink), and the first line runs out to the clock on faint leader dots.
  programs.starship = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    settings = {
      <<#:Segments>>
    };
  };
}
``

## Segments

The prompt is two lines. The first holds the directory slug between two runs of
shade glyphs, then git state, jobs and shell, a fill, and on the far side the
last command's duration and the clock. The second line is only the caret.

``nix:name=format:
format = "[░▒▓](base07)$directory[▓▒░](base07) $git_branch$git_state$git_status$jobs$shell$fill $cmd_duration$time\n$character";
``

The caret is the one place the accent (``base09``) appears. After a failed
command it turns ``base08`` instead.

``nix:name=character:
character = {
  success_symbol = "[❯](bold base09)";
  error_symbol = "[❯](bold base08)";
};
``

The directory is paper on ink: ``base00`` text on a ``base07`` ground, the same
ink the shade glyphs in the format fade out from. The read-only marker keeps
the ground so the slug stays one solid piece.

``nix:name=directory:
directory = {
  truncation_length = 4;
  style = "bold fg:base00 bg:base07";
  read_only_style = "fg:base00 bg:base07";
  format = "[ $path ]($style)[$read_only]($read_only_style)";
};
``

The fill is the row of leader dots, kept faint so it reads as a rule and not as
content.

``nix:name=fill:
fill = {
  symbol = "·";
  style = "base02";
};
``

Starship's clock is off by default. This one is muted and written out long,
like ``Fri, Dec 18 at 10:29``.

``nix:name=time:
time = {
  disabled = false;
  style = "base04";
  format = "[$time]($style)";
  time_format = "%a, %b %e at %I:%M";
};
``

The branch is plain ink with no icon.

``nix:name=git_branch:
git_branch = {
  style = "bold base07";
  format = "[$branch]($style) ";
};
``

Git status is cut down to two counts, staged and modified. ``\${count}`` is
escaped so that nix leaves it alone and starship receives ``${count}``. The staged
colour, and the duration colour below, are interpolated from
``config.lib.stylix.colors`` as hex instead of being named.

``nix:name=git_status:
git_status = {
  format = "[$staged](#${config.lib.stylix.colors.base0B})[$modified](base08)";
  staged = "+\${count} ";
  modified = "~\${count} ";
};
``

``nix:name=cmd_duration:
cmd_duration.format = "[took $duration](#${config.lib.stylix.colors.base0A}) ";
``
