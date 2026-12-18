``attr:
title "Treesitter"
kind "bundle"
tool "neovim"
layer "home/common"
``

# Treesitter

Parsers for [Neovim](neovim.mg), and the plugins built on them.

## Highlighting

Lux installs the parsers but nothing starts them. Until lux-treesitter exists,
this starts highlighting for every filetype that has a parser, and maps two
filetypes onto parsers with a different name. It is tangled into the core's
``fnl/plugin_setup.fnl``.

``fennel:name=stopgap:
;; [treesitter] auto_highlight = "all" and parser_map
(vim.treesitter.language.register :fennel :lisp)
(vim.treesitter.language.register :janet_simple :janet)
(vim.api.nvim_create_autocmd :FileType
                             {:group (vim.api.nvim_create_augroup :lux-treesitter-stopgap
                                                                  {})
                              :callback #(pcall vim.treesitter.start $1.buf)})
``

## Context and tags

``fennel:file="home/common/neovim/fnl/plugins/treesitter.fnl":
(local treesitter-context (require :treesitter-context))
(treesitter-context.setup)

(local nvim-ts-autotag (require :nvim-ts-autotag))
(nvim-ts-autotag.setup)
``

## Comments

ts-comments picks the comment string from the syntax tree. Janet needs telling.

``fennel:file="home/common/neovim/fnl/plugins/ts-comments.fnl":
(local ts-comments (require :ts-comments))

(ts-comments.setup {:lang {:janet "# %s"}})
``

## Plugins

One rock per parser.

``toml:name=rocks:
tree-sitter-json = "0.0.41"
tree-sitter-javascript = "0.0.41"
tree-sitter-toml = "0.0.31"
tree-sitter-bash = "0.0.50"
tree-sitter-css = "0.0.39"
tree-sitter-comment = "0.0.33"
tree-sitter-diff = "0.0.43"
tree-sitter-gitignore = "0.0.29"
tree-sitter-html = "0.0.40"
tree-sitter-markdown = "0.0.53"
tree-sitter-markdown_inline = "0.0.53"
tree-sitter-nix = "0.0.73"
tree-sitter-lua = "0.0.44"
tree-sitter-python = "0.0.57"
tree-sitter-rust = "0.0.59"
tree-sitter-sql = "0.0.58"
tree-sitter-svelte = "0.0.33"
tree-sitter-tsx = "0.0.37"
tree-sitter-typescript = "0.0.38"
tree-sitter-typst = "0.0.39"
tree-sitter-jsonc = "0.0.29"
tree-sitter-yaml = "0.0.39"
tree-sitter-clojure = "0.0.32"
tree-sitter-fennel = "0.0.37"
tree-sitter-janet_simple = "0.0.37"
tree-sitter-cpp = "0.0.51"
tree-sitter-kotlin = "0.0.48"
tree-sitter-kdl = "0.0.32"
``

``toml:name=git:
[dependencies."ts-comments.nvim"]
git = "folke/ts-comments.nvim"
version = "v1.5.0"

[dependencies."nvim-ts-autotag"]
git = "windwp/nvim-ts-autotag"
version = "d7220b55e16ed3c04e88086256def5d282429493"

[dependencies."nvim-treesitter-context"]
git = "nvim-treesitter/nvim-treesitter-context"
version = "8decd73460d26ef0a0befb745d022dd1fc2c38b8"
``
