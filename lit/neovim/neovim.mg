``attr:
title "Neovim"
kind "tool"
layer "home/common"
``

# Neovim

The editor. Its configuration is written in Fennel, its plugins are installed
by lux, and nix supplies the editor itself plus whatever can't be built at
runtime. This document is the core: the nix module, startup, and the pieces
every bundle relies on. The rest is split into bundles, and each one tangles
its own parts into the shared files declared here and in [Lux](lux.mg).

- [Lux](lux.mg): the plugin manifest
- [Thyme](thyme.mg): the Fennel compiler's configuration
- [Key bindings](binds.mg): the macro bundles bind keys with
- [Completion](completion.mg): blink
- [Languages](languages.mg): LSP servers, formatting, language plugins
- [Janet](janet.mg): REPL and a language server built here
- [Treesitter](treesitter.mg): parsers and what is built on them
- [Interface](interface.mg): theme, statusline, pickers, key hints
- [Editing](editing.mg): motions, git hunks
- [Filetypes](filetypes.mg): detection and per-filetype settings
- [Desktop additions](desktop.mg): what hosts with a desktop add

## The module

The module is assembled from the bundles. Each reference below is a bundle
putting its own lines into ``let``, ``home.file`` or ``home.packages``.

``nix:file="home/common/neovim/default.nix":
{
  pkgs,
  config,
  nixpkgs-unstable,
  theme,
  ...
}:
let
  <<filetypes:nix-let>>

  <<janet:nix-let>>

  <<completion:nix-let>>

in
{
  imports = [ ./nixd.nix ];

  home = {
    file = {
      <<filetypes:nix-files>>

      <<languages:nix-files>>

      <<config-files>>

      <<lux:nix-files>>

      <<completion:nix-files>>
    };

    packages = with pkgs; [
      ripgrep
      tree-sitter

      <<interface:nix-packages>>

      <<janet:nix-packages>>
    ];

    sessionVariables = {
      VISUAL = "nvim";
      SUDO_EDITOR = "nvim";
      LD_LIBRARY_PATH = "${pkgs.stdenv.cc.cc.lib}/lib";
    };
  };

  stylix.targets.neovim.enable = false;

  <<startup>>
}
``

Stylix's own neovim target is switched off because the colourscheme is chosen
in [Interface](interface.mg) from the scheme name instead.

### Configuration files

The Fennel sources are linked out of the store, straight to the checkout, so an
edit takes effect on the next start without a rebuild. ``createSymlink`` is the
helper from ``home/common/default.nix`` that does this on workstations and falls
back to a store path on standalone profiles.

``nix:name=config-files:
".config/nvim/fnl" = {
  source = config.lib.meta.createSymlink "home/common/neovim/fnl";
};

".config/nvim/.nvim-thyme.fnl" = {
  source = ./.nvim-thyme.fnl;
};
``

## Startup

``init.lua`` is generated from this string. It does three things in order:
bootstraps lux, hands the theme to Lua as two globals, and installs thyme's
loader so that ``require`` can find Fennel modules. If thyme isn't installed yet
(a first run), it says so and stops there instead of erroring.

``nix:name=startup:
programs.neovim = {
  defaultEditor = true;
  enable = true;
  initLua =
    #lua
    ''
      -- Loads lux.so (nix-provided, symlinked into stdpath("data")) and installs lux.nvim on first
      -- run. Once installed, lux.nvim is loaded synchronously right here.
      vim.pack.add({ "https://github.com/lumen-oss/luxstrap.nvim" }, { load = true })
      -- lux installs into site/pack/lux/start, which nvim only adds to rtp
      -- after init.lua finishes. Load it now so require("thyme") below works.
      vim.cmd.packloadall()

      vim.g.stylix_theme = "${theme.scheme}"
      vim.g.stylix_appearance = "${theme.appearance}"

      local ok, thyme = pcall(require, "thyme")
      if ok then
      table.insert(package.loaders, function(...)
      return thyme.loader(...)
      end)
      local thyme_cache_prefix = vim.fn.stdpath("cache") .. "/thyme/compiled"
      vim.opt.rtp:prepend(thyme_cache_prefix)
      -- thyme reads .nvim-thyme.fnl via vim.secure.read, which resolves the
      -- symlink to a /nix/store path that changes on every edit. Trust it
      -- here so the prompt never fires; the file is nix-managed, not
      -- project-local.
      vim.secure.trust({
      action = "allow",
      path = vim.fn.stdpath("config") .. "/.nvim-thyme.fnl",
      })
      thyme.setup()
      require("general_config")
      require("plugin_setup")
      else
      vim.notify("nvim-thyme not installed yet - watch :messages, then :Lux sync and restart", vim.log.levels.WARN)
      end
    '';
};
``

## General configuration

Leader keys and a clipboard yank, set before any plugin loads.
[Janet](janet.mg) adds its REPL settings at the end.

``fennel:file="home/common/neovim/fnl/general_config.fnl":
(set vim.g.mapleader " ")
(set vim.g.maplocalleader ",")

(vim.keymap.set :n :<Leader>y "\"+y" {:desc "Yank to clipboard"})
(vim.keymap.set :v :<Leader>y "\"+y" {:desc "Yank to clipboard"})

<<janet:conjure>>
``

## Plugin setup

A stand-in for what rocks-config did before the move to lux. It sets options,
calls ``setup`` on plugins that need nothing else, and then loads every module
under ``fnl/plugins/``.

``fennel:file="home/common/neovim/fnl/plugin_setup.fnl":
;; Stopgap for what rocks-config.nvim and rocks-treesitter.nvim did, until
;; lux-config.nvim / lux-treesitter.nvim are published. Mirrors the commented
;; sections at the bottom of lux.toml; delete each part as its port lands.

<<options>>

<<auto-setup>>

<<loader>>

<<treesitter:stopgap>>
``

``fennel:name=options:
;; [config.options]
(each [k v (pairs {:cursorline true
                   :expandtab true
                   :foldlevelstart 99
                   :guifont "MonoLisa Nerd Font"
                   :number true
                   :shiftwidth 2
                   :smartindent true
                   :tabstop 2
                   :timeout true
                   :timeoutlen 300
                   :equalalways false
                   :winborder :rounded
                   :winwidth 10
                   :winminwidth 10})]
  (tset vim.o k v))
``

``fennel:name=auto-setup:
;; [config] auto_setup: plugins with no fnl/plugins/ module but a setup().
(each [_ mod (ipairs [:lazydev :blink.indent :nvim-web-devicons])]
  (let [(ok m) (pcall require mod)]
    (when (and ok (= (type m) :table) m.setup)
      (m.setup {}))))
``

Each bundle's plugin files are picked up by name from the runtime path, so a
bundle adds a plugin by tangling a file into ``fnl/plugins/`` and nothing here
changes. A module that fails is reported and skipped.

``fennel:name=loader:
;; plugins/<name> modules. One failure shouldn't take down the rest.
(each [_ path (ipairs (vim.api.nvim_get_runtime_file :fnl/plugins/*.fnl true))]
  (let [name (vim.fn.fnamemodify path ":t:r")
        (ok err) (pcall require (.. :plugins. name))]
    (when (not ok)
      (vim.notify (.. :plugins/ name ": " (tostring err)) vim.log.levels.ERROR))))
``

## Plugins

Thyme itself, and plenary, which other plugins depend on.

``toml:name=rocks:
"nvim-thyme" = "1.6.1"
"plenary.nvim" = "scm"
``
