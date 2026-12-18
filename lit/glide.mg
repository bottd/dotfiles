``attr:
title "Glide"
kind "tool"
layer "home/common"
``

# Glide

The browser, a Firefox fork configured in TypeScript. Both modules here are
imported by ``home/desktop``, so only hosts with a desktop get them.

## Default browser

Linux takes the default from XDG mime associations. macOS has no declarative
equivalent, so ``duti`` sets it during activation.

``nix:file="home/common/browser.nix":
{ lib, pkgs, ... }: {
  home.sessionVariables = {
    BROWSER = "glide";
  };

  xdg.mimeApps = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    defaultApplications = lib.genAttrs [
      "text/html"
      "application/xhtml+xml"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "x-scheme-handler/about"
      "x-scheme-handler/unknown"
      "x-scheme-handler/ftp"
      "x-scheme-handler/chrome"
      "application/x-extension-htm"
      "application/x-extension-html"
      "application/x-extension-shtml"
      "application/x-extension-xhtml"
      "application/x-extension-xht"
    ] (_: "glide.desktop");
  };

  home.activation.defaultBrowser = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
    lib.hm.dag.entryAfter [ "trampolineApps" ] ''
      ${pkgs.duti}/bin/duti -s app.glide-browser.glide http
      ${pkgs.duti}/bin/duti -s app.glide-browser.glide public.html all
      ${pkgs.duti}/bin/duti -s app.glide-browser.glide public.xhtml all
    ''
  );
}
``

## Module

``nix:file="home/common/glide/default.nix":
{
  config,
  inputs,
  lib,
  pkgs,
  nixpkgs-unstable,
  ...
}:
let
  <<palette>>

  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  glidePackages = inputs.glide.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [ inputs.glide.homeModules.default ];

  programs.glide-browser = {
    enable = true;

    <<package>>

    <<policies>>
  };

  <<darwin>>

  <<config-files>>
}
``

### Package

``nix:name=package:
# wrapFirefox rewrites the .app bundle on darwin, which breaks its code
# signature and gets it SIGKILLed at launch. The module wraps any non-null
# package, so there the signed upstream app is installed directly and the
# policies go through defaults instead.
package =
  if isDarwin then
    null
  else
    nixpkgs-unstable.wrapFirefox (glidePackages.glide-browser-bin-unwrapped.override {
      inherit (config.programs.glide-browser) policies;
    }) { pname = "glide-browser-bin"; };
``

### Policies

The home page and search engines are enterprise policies, which apply before
the configuration file loads. The niri launcher reads ``SearchEngines`` from here
too, so the two can't disagree about the default.

``nix:name=policies:
policies.Homepage = {
  URL = "https://drake.bot";
  StartPage = "homepage";
};

policies.SearchEngines = {
  Default = "Kagi";
  Remove = [
    "Google"
    "Bing"
    "DuckDuckGo"
    "Amazon.com"
    "eBay"
    "Wikipedia (en)"
    "Perplexity"
  ];
  Add = [
    {
      Name = "Kagi";
      URLTemplate = "https://kagi.com/search?q={searchTerms}";
      Method = "GET";
      IconURL = "https://kagi.com/favicon.ico";
      SuggestURLTemplate = "https://kagi.com/api/autosuggest?q={searchTerms}";
      Alias = "kagi";
    }
  ];
};
``

On macOS the signed app is installed as it is, and the same policies reach it
through ``defaults``.

``nix:name=darwin:
home.packages = lib.optional isDarwin glidePackages.glide-browser-bin-unwrapped;

# macOS Gecko reads enterprise policies from the app's bundle-id domain.
targets.darwin.defaults = lib.mkIf isDarwin {
  "app.glide-browser.glide" = {
    EnterprisePoliciesEnabled = true;
  }
  // config.programs.glide-browser.policies;
};
``

### Configuration files

``nix:name=config-files:
xdg = {
  configFile = {
    "glide/glide.ts".source = config.lib.meta.createSymlink "home/common/glide/config/glide.ts";
    # Chrome rules live in the repo (live-editable via <leader>c); only the
    # palette is generated, so a scheme switch restyles without touching them.
    "glide/press.css".source = config.lib.meta.createSymlink "home/common/glide/config/press.css";
    "glide/press-palette.css".source = pressTokens;
  };
};
``

## Configuration

Key maps, sidebar tabs on the right, and the extensions to install.
``glide.d.ts`` beside it is the type declarations glide ships, and is left as it
is.

``typescript:file="home/common/glide/config/glide.ts":
/// <reference types="./glide.d.ts" />

// The startup/home page is set by policy in default.nix, which applies
// before this config loads.
glide.o.newtab_url = "https://drake.bot";

glide.keymaps.set("normal", "<leader>c", "config_reload");

// Dither Press chrome: rules in press.css, palette generated from Stylix.
Promise.all([
  glide.fs.read("press-palette.css", "utf8"),
  glide.fs.read("press.css", "utf8"),
])
  .then(([palette, rules]) =>
    glide.styles.add(palette + rules, { id: "dither-press", overwrite: true }),
  )
  .catch((error) => {
    console.error("Dither Press: failed to load chrome styles", error);
  });

glide.prefs.set("sidebar.revamp", true);
glide.prefs.set("sidebar.verticalTabs", true);
glide.prefs.set("sidebar.position_start", false); // tabs on the right

type Addon = glide.AddonInstallOptions & {
  url: string;
};
const addons: Addon[] = [
  {
    url: "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi",
    private_browsing_allowed: true,
  },
  {
    url: "https://addons.mozilla.org/firefox/downloads/latest/privacy-badger17/latest.xpi",
    private_browsing_allowed: true,
  },
  {
    url: "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi",
  },
  {
    url: "https://addons.mozilla.org/firefox/downloads/latest/kagi-search-for-firefox/latest.xpi",
  },
  {
    url: "https://addons.mozilla.org/firefox/downloads/latest/remove-youtube-s-suggestions/latest.xpi",
  },
  {
    url: "https://addons.mozilla.org/firefox/downloads/latest/per-tab-volume-control-xpi/latest.xpi",
    private_browsing_allowed: true,
  },
  {
    // Saves pages to deck.drena.haus (loge); sign in via the extension's options.
    url: "https://addons.mozilla.org/firefox/downloads/latest/readeck/latest.xpi",
  },
  {
    url: "https://addons.mozilla.org/firefox/downloads/latest/no-noise-linkedin/latest.xpi",
  },
];

addons.forEach(({ url, ...options }) => glide.addons.install(url, options));
``

## Chrome

The browser's own interface is styled as [Dither Press](dither-press.mg). The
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
