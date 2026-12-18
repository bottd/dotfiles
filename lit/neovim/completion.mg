``attr:
title "Completion"
kind "bundle"
tool "neovim"
layer "home/common"
``

# Completion

The blink plugins for [Neovim](neovim.mg): completion and auto-pairs.

## blink.cmp

Tab accepts (the ``super-tab`` preset), the first item is preselected and
inserted as it is highlighted, and documentation and signature help open on
their own. The capabilities blink advertises are handed to every LSP server in
[Languages](languages.mg).

``fennel:file="home/common/neovim/fnl/plugins/blink.fnl":
(local blink (require :blink.cmp))

(blink.setup {:keymap {:preset :super-tab}
              :term {:enabled true}
              :signature {:enabled true}
              :appearance {:kind_icons {}}
              :fuzzy {:sorts [:exact :score :sort_text]}
              :sources {:default [:lsp :path :snippets :buffer :omni :cmdline]}
              :completion {:keyword {:range :prefix}
                           :documentation {:auto_show true}
                           :ghost_text {:enabled true}
                           :list {:selection {:preselect true
                                              :auto_insert true}}
                           :menu {:draw {:treesitter [:lsp]
                                         :columns [[:source_name]
                                                   [:kind_icon]
                                                   [:kind]
                                                   {1 :label
                                                    2 :label_description
                                                    :gap 1}]}}}})
``

## blink.pairs

``fennel:file="home/common/neovim/fnl/plugins/blink-pairs.fnl":
(local pairs (require :blink.pairs))

; native lib comes from nixpkgs (see neovim/default.nix); download() can't run
; on a lux install since it needs a git checkout
(pairs.setup {})
``

## Native libraries

Both plugins have a Rust half. Lux installs them as bare rocks, so they can't
download or build it themselves, and nix supplies the libraries instead. The
versions asserted here have to move together with the pins below.

``nix:name=nix-let:
blinkCmp = nixpkgs-unstable.vimPlugins.blink-cmp;
blinkPairs = nixpkgs-unstable.vimPlugins.blink-pairs;
libExt = pkgs.stdenv.hostPlatform.extensions.sharedLibrary; # .dylib on darwin, .so on linux
``

``nix:name=nix-files:
# lux installs blink.* as bare rocks (no .git, no cargo build), so their
# download/build helpers can't run. Take the native libs from nixpkgs,
# whose versions must match the lux.toml pins (assert below).
# blink.cmp: `require("blink_cmp_fuzzy")` searches $rtp/lua/?.so on every
# platform; a dylib loads fine under that name.
".config/nvim/lua/blink_cmp_fuzzy.so".source =
  assert blinkCmp.version == "1.10.2";
  "${blinkCmp}/target/release/libblink_cmp_fuzzy${libExt}";
# blink.pairs (via blink.lib): resolves $rtp/lib/lib<name>.{so,dylib}.
".config/nvim/lib/libblink_pairs_parser${libExt}".source =
  assert blinkPairs.version == "0.7.1";
  "${blinkPairs}/lib/libblink_pairs_parser${libExt}";
``

## Plugins

``toml:name=git:
[dependencies."blink.cmp"]
git = "Saghen/blink.cmp"
version = "v1.10.2"

[dependencies."blink.lib"]
git = "Saghen/blink.lib"
version = "fd9a48ebbe6ec30d5dfcc5b42c243941ccdca1aa"

[dependencies."blink.pairs"]
git = "Saghen/blink.pairs"
version = "v0.7.1"
``
