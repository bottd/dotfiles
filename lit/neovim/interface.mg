``attr:
title "Interface"
kind "bundle"
tool "neovim"
layer "home/common"
``

# Interface

How [Neovim](neovim.mg) looks and how things in it are found.

## Theme

Startup passes the stylix scheme name and appearance in as globals, and the
colourscheme is picked from them here, so the editor follows the light and dark
variants along with everything else.

``fennel:file="home/common/neovim/fnl/plugins/theme.fnl":
(set vim.o.background vim.g.stylix_appearance)
(match vim.g.stylix_theme
  :primer
  (if (= vim.g.stylix_appearance :light)
      (vim.cmd.colorscheme :github_light)
      (vim.cmd.colorscheme :github_dark))
  ;; melange picks light/dark off vim.o.background, set above
  :melange
  (vim.cmd.colorscheme :melange))
``

## Statusline

One global statusline, with the file name in each window's winbar instead.

``fennel:file="home/common/neovim/fnl/plugins/lualine.fnl":
(local lualine (require :lualine))
(lualine.setup {:options {:theme :auto
                          :icons_enabled true
                          :globalstatus true
                          :component_separators "|"
                          :section_separators {:left "" :right ""}
                          :disabled_filetypes {}}
                :sections {:lualine_a [:mode]
                           :lualine_b [:branch :diff :diagnostics]
                           :lualine_c []
                           :lualine_x [:encoding :filetype]
                           :lualine_y [:progress]
                           :lualine_z [:location]}
                :winbar {:lualine_a [:filename]}
                :inactive_winbar {:lualine_a [:filename]}
                :tabline {}
                :extensions {}})
``

## Key hints

``<leader>w`` is a proxy for ``<C-w>``, so every window command is also under the
leader, with hints.

``fennel:file="home/common/neovim/fnl/plugins/which-key.fnl":
(local wk (require :which-key))

(wk.add [{1 :<C-w><space> 2 #(wk.show {:keys :<C-w> :loop true})}
         {1 :<leader>w
          :group :windows
          :proxy :<c-w>
          :expand #((. (require :which-key.extras) :expand :win))}])
``

## Snacks

Pickers under ``<leader>f``, the dashboard, zen mode, and the lazygit and
git-browse commands. ``lazygit`` itself is installed by [Git](../git.mg).

``fennel:file="home/common/neovim/fnl/plugins/snacks.fnl":
(local snacks (require :snacks))
(local wk (require :which-key))

(snacks.setup {:bigfile {:enabled true}
               :gitbrowse {:enabled true}
               :lazygit {:enabled true}
               :zen {:enabled true}
               :win {:enabled true}
               :picker {:layout {:preset :ivy_split}}
               :styles {:zen {:backdrop {:transparent false}}}
               :image (or vim.g.dotfiles_snacks_image {:enabled false})
               :dashboard {:enabled true
                           :sections [{:section :terminal
                                       :cmd "fortune -s | cowsay -f stegosaurus"
                                       :hl :header
                                       :height 24
                                       :width 68}
                                      {:icon " "
                                       :title :Projects
                                       :section :projects
                                       :indent 2
                                       :padding 1}
                                      {:icon " "
                                       :title "Recent Files"
                                       :section :recent_files
                                       :indent 2
                                       :padding 1}]}})

(wk.add [{1 :<leader>gg 2 #(Snacks.lazygit) :desc :Lazygit}
         {1 :<leader>gw
          2 #(Snacks.gitbrowse)
          :desc "Open in browser"
          :icon " "}
         {1 :<leader>wz 2 #(Snacks.zen) :desc "Zen mode" :icon "󱅻 "}
         {1 :<leader>f :group :Find}
         {1 :<leader>ff 2 #(Snacks.picker.files) :desc :Files}
         {1 :<leader>fs 2 #(Snacks.picker.grep) :desc :String}
         {1 :<leader>fb 2 #(Snacks.picker.buffers) :desc :Buffer}
         {1 :<leader>fk 2 #(Snacks.picker.keymaps) :desc :Keymap}
         {1 :<leader>fh 2 #(Snacks.picker.help) :desc "Help Pages"}
         {1 :<leader>fm 2 #(Snacks.picker.man) :desc "Man Pages"}])
``

The dashboard's header is a command, so its two programs have to be installed.

``nix:name=nix-packages:
# for startup dashboard
cowsay
fortune
``

## File browser

``fennel:file="home/common/neovim/fnl/plugins/fyler.fnl":
(local fyler (require :fyler))

(fyler.setup {:integrations {:icon :nvim_web_devicons}})

(vim.keymap.set :n :<C-n> #(fyler.toggle {:kind :float})
                {:desc "Fyler - toggle"})
``

## Plugins

``toml:name=rocks:
"which-key.nvim" = "3.17.0"
"nvim-web-devicons" = "0.100"
"helpview.nvim" = "2.2.0"
"nui.nvim" = "0.4.0"
``

``toml:name=git:
[dependencies."github-nvim-theme"]
git = "projekt0n/github-nvim-theme"
version = "v1.1.2"

[dependencies."melange-nvim"]
git = "savq/melange-nvim"
version = "v0.9.0"

[dependencies."blink.indent"]
git = "Saghen/blink.indent"
version = "v2.3.0"

[dependencies."fyler.nvim"]
git = "A7Lavinraj/fyler.nvim"
version = "v2.0.0"

[dependencies."lualine.nvim"]
git = "nvim-lualine/lualine.nvim"
version = "221ce6b2d999187044529f49da6554a92f740a96"

[dependencies."snacks.nvim"]
git = "folke/snacks.nvim"
version = "882c996cf28183f4d63640de0b4c02ec886d01f2"
``
