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

The configuration it links is in [Configuration](config.mg), and the styling
of the browser's own interface in [Chrome](chrome.mg).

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
  <<chrome:palette>>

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
