``attr:
title "Editing"
kind "bundle"
tool "neovim"
layer "home/common"
``

# Editing

Moving around and changing text in [Neovim](neovim.mg).

## Flash

``fennel:file="home/common/neovim/fnl/plugins/flash.fnl":
(local flash (require :flash))

(flash.setup {})

(vim.keymap.set [:n :x :o] :s flash.jump {:desc :Flash})

(vim.keymap.set [:n :o :x] :S flash.treesitter {:desc "Flash Treesitter"})

(vim.keymap.set :o :r flash.remote {:desc "Remote Flash"})

(vim.keymap.set [:o :x] :R flash.treesitter_search {:desc "Treesitter Search"})

(vim.keymap.set :c :<c-s> flash.toggle {:desc "Toggle Flash Search"})
``

## Git hunks

Hunk actions sit under ``<leader>h``, registered with the ``binds`` macro from the
core.

``fennel:file="home/common/neovim/fnl/plugins/gitsigns.fnl":
(local gitsigns (require :gitsigns))
(import-macros {: binds : group} :macro.binds)

(gitsigns.setup {})

;; A text object, so operator-pending and visual only: `binds` registers in
;; normal mode, where an `ih` map makes `i` wait out timeoutlen.
(vim.keymap.set [:o :x] :ih #(gitsigns.select_hunk) {:desc "Select hunk"})

(binds [(group "Git hunks" :<leader>h
               [[:s #(gitsigns.stage_hunk) "Stage hunk"]
                [:r #(gitsigns.reset_hunk) "Reset hunk"]
                [:S #(gitsigns.stage_buffer) "Stage buffer"]
                [:R #(gitsigns.reset_buffer) "Reset buffer"]
                [:p #(gitsigns.preview_hunk) "Preview hunk"]
                [:i #(gitsigns.preview_hunk_inline) "Preview hunk inline"]
                [:b #(gitsigns.blame_line {:full true}) "Blame line"]
                [:d #(gitsigns.diffthis) "Diff this"]
                [:D #(gitsigns.diffthis "~") "Diff this ~"]
                [:Q #(gitsigns.setqflist :all) "All hunks to quickfix"]
                [:q #(gitsigns.setqflist) "Hunks to quickfix"]])])
``

## Package versions

Shows the latest version beside each dependency in a ``package.json``, hiding
the ones already up to date.

``fennel:file="home/common/neovim/fnl/plugins/package-info.fnl":
(local package-info (require :package-info))

(package-info.setup {:hide_up_to_date true})
``

## Plugins

``toml:name=rocks:
"flash.nvim" = "2.1.0"
"nvim-parinfer" = "1.2.0"
``

``toml:name=git:
[dependencies."gitsigns.nvim"]
git = "lewis6991/gitsigns.nvim"
version = "v2.1.0"

[dependencies."package-info.nvim"]
git = "vuki656/package-info.nvim"
version = "b86cf49efc3855dd94afb33304b278f6f122bf1a"
``
