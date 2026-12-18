``attr:
title "Chrome"
kind "bundle"
tool "glide"
layer "home/common"
``

# Chrome

How [Glide](glide.mg)'s own interface is styled.

The browser's own interface is styled as [Dither Press](../dither-press.mg). The
rules are a file in the repository, linked in place so they can be edited and
reloaded with ``<leader>c``.

``css:file="home/common/glide/config/press.css":
/* Dither Press browser chrome.
 *
 * Colours and sizes come from press-palette.css, which Home Manager writes
 * from the Dither Press tokens. Same rules as the desktop: square trims, ink
 * keylines, and the accent plate printed off-register behind whatever has
 * focus. No blur, no rounded pills. */

:root {
  --toolbarbutton-border-radius: 0px !important;
  --border-radius-small: 0px !important;
  --border-radius-medium: 0px !important;
  --arrowpanel-border-radius: 0px !important;
}

/* Tabs (vertical, sidebar.revamp). The selected tab is the stamped chip. */
.tabbrowser-tab .tab-background {
  border-radius: 0 !important;
  box-shadow: none !important;
}

.tabbrowser-tab:not([selected]):hover .tab-background {
  background: var(--press-hover) !important;
}

.tabbrowser-tab[selected] .tab-background {
  background: var(--press-paper) !important;
  outline: var(--press-rule-width) solid var(--press-ink) !important;
  outline-offset: calc(-1 * var(--press-rule-width)) !important;
  box-shadow: var(--press-offset) var(--press-offset) 0 var(--press-plate) !important;
}

.tabbrowser-tab[selected] .tab-label {
  font-weight: 600 !important;
}

/* Address bar: a ruled field at rest, inked and plated while typing. */
.urlbar-background {
  border-radius: 0 !important;
  border: 1px solid var(--press-rule) !important;
  background: var(--press-paper) !important;
  box-shadow: none !important;
}

#urlbar[focused] > .urlbar-background {
  border-color: var(--press-ink) !important;
  outline: none !important;
  box-shadow: var(--press-offset) var(--press-offset) 0 var(--press-plate) !important;
}

/* Selected result is reversed out, like the bar's tooltips. */
.urlbarView-row[selected] > .urlbarView-row-inner {
  border-radius: 0 !important;
  background: var(--press-ink) !important;
  color: var(--press-paper) !important;
}

.urlbarView-row[selected] > .urlbarView-row-inner * {
  color: inherit !important;
}

#urlbar-input::selection {
  background: var(--press-plate);
  color: var(--press-paper);
}

/* Menus and panels: trimmed cards with an ink keyline. */
menupopup,
panel {
  --panel-border-radius: 0px !important;
  --panel-border-color: var(--press-ink) !important;
}

.urlbar-icon,
.urlbar-page-action,
.toolbarbutton-1 > .toolbarbutton-icon,
.toolbarbutton-1 > .toolbarbutton-badge-stack {
  border-radius: 0 !important;
}
``

The palette is the generated half: the Dither Press tokens written out as CSS
custom properties, so switching scheme restyles the chrome without touching the
rules.

``nix:name=palette:
# Dither Press tokens (home/common/dither-press.nix) as CSS custom
# properties for the chrome (press.css).
pressTokens = pkgs.writeText "press-palette.css" ''
  :root {
  ${
    lib.concatStrings (
      lib.mapAttrsToList (token: value: "  --press-${token}: ${value};\n") config.lib.ditherPress.tokens
    )
  }}
'';
``
