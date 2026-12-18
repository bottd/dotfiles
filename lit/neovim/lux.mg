``attr:
title "Lux"
kind "bundle"
tool "neovim"
layer "home/common"
``

# Lux

Lux installs [Neovim](neovim.mg)'s plugins from ``lux.toml``. This document owns
the shape of that file. The pins themselves live with the bundle that uses each
plugin, and are pulled in here at the place they belong.

## The manifest

A plugin is pinned in one of two ways, and a bundle can have a block for each:

- ``rocks``: a luarocks package, one ``name = "version"`` line
- ``git``: a git dependency, a ``[dependencies."name"]`` table

TOML needs every plain key of ``[dependencies]`` to come before the first
sub-table, so all the ``rocks`` blocks come first and the ``git`` blocks after.

``toml:file="home/common/neovim/lux.toml":
package = "neovim-config"
version = "1.0.0"
lua = "5.1"               # lux.nvim requires 5.1, don't change

[description]
labels = ["neovim"]

[run]
command = "nvim"

[build]
type = "builtin"

[dependencies]
# rocks.nvim and its extensions. lux.nvim now does what rocks-git/edit/dev did.
# rocks-config and rocks-treesitter have no lux ports yet (lux-config.nvim,
# lux-treesitter.nvim); fnl/plugin_setup.fnl stands in for rocks-config.
# "rocks.nvim" = "2.49.1"
# "rocks-config.nvim" = "3.2.0"
# "rocks-dev.nvim" = "1.8.1"
# "rocks-git.nvim" = "2.6.0"
# "rocks-treesitter.nvim" = "1.3.2"
# "rocks-edit.nvim" = "scm"

<<neovim:rocks>>
<<interface:rocks>>
<<editing:rocks>>
<<treesitter:rocks>>
<<languages:rocks>>

# Git dependencies: rocks-git's `rev` becomes lux's `version` (tag or SHA).
#
# lualine, nvim-ts-autotag, nvim-treesitter-context, snacks and package-info
# were "scm" luarocks deps, but scm rocks only live on luarocks.org/dev.
# Enabling dev packages makes lux also probe rocks-binaries/dev/, which 404s
# and aborts every sync, so they're pinned git deps at HEAD instead.
<<completion:git>>

<<languages:git>>

<<janet:git>>

<<treesitter:git>>

<<interface:git>>

<<editing:git>>

# --- rocks-config.nvim (no lux port yet) -----------------------------------
# Bundles mapped several plugins onto one fnl/plugins/<bundle>.fnl. The
# stopgap loader just requires every fnl/plugins/*.fnl, so these are unused.
#
# [bundles.blink]
# items = ["blink.cmp"]
#
# [bundles.lsp]
# items = ["lsp_lines.nvim", "nvim-lspconfig"]
#
# [bundles.theme]
# items = ["github-nvim-theme", "melange-nvim"]
#
# [bundles.treesitter]
# items = ["nvim-treesitter-context", "nvim-ts-autotag"]
#
# Migration guide says these become [neovim.config] / [neovim.config.options]
# once lux-config.nvim exists. Until then the options are mirrored in
# fnl/plugin_setup.fnl.
#
# [config]
# auto_setup = true
#
# [config.options]
# cursorline = true
# expandtab = true
# foldlevelstart = 99
# guifont = "MonoLisa Nerd Font"
# number = true
# shiftwidth = 2
# smartindent = true
# tabstop = 2
# timeout = true
# timeoutlen = 300
# equalalways = false
# winborder = "rounded"
# winwidth = 10
# winminwidth = 10

# --- rocks-treesitter.nvim (no lux port yet) -------------------------------
# Parsers above still install. Highlighting is started by the FileType autocmd
# in fnl/plugin_setup.fnl; auto_install has no equivalent.
#
# [treesitter]
# auto_highlight = "all"
# auto_install = "prompt"
#
# [treesitter.parser_map]
# lisp = "fennel"
# janet = "janet_simple"
``

The commented sections at the end record what rocks-config and
rocks-treesitter used to do. ``fnl/plugin_setup.fnl`` stands in for them until
lux has its own ports.

## Adding a plugin

``:Lux add`` and ``:Lux remove`` edit ``lux.toml`` directly, which is why the file
is linked out of the store. After one, ``mweb check`` reports the file as
drifted. Move the new pin into the ``rocks`` or ``git`` block of the bundle it
belongs to and tangle again.

## Nix

``nix:name=nix-files:
# Out-of-store so `:Lux add`/`:Lux remove` edit the tracked file.
".config/nvim/lux.toml" = {
  source = config.lib.meta.createSymlink "home/common/neovim/lux.toml";
};

# luxstrap downloads a prebuilt lux.so that needs libz.so.1, which
# NixOS doesn't provide. With one already here it skips the download.
".local/share/nvim/lux.so".source =
  "${nixpkgs-unstable.luajitPackages.lux-lua}/share/lux-lua/jit/lux.so";
``
