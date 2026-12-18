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
- [Completion](completion.mg): blink
- [Languages](languages.mg): LSP servers, formatting, language plugins
- [Treesitter](treesitter.mg): parsers and what is built on them
- [Interface](interface.mg): theme, statusline, pickers, key hints
- [Editing](editing.mg): motions, git hunks
- [Filetypes](filetypes.mg): detection and per-filetype settings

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

  <<languages:nix-let>>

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

      <<languages:nix-packages>>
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

## Thyme

nvim-thyme compiles Fennel to Lua on demand and caches the result. This is its
configuration, mostly upstream's recommended values. It is linked from the
store, which is why startup has to trust it explicitly.

``fennel:file="home/common/neovim/.nvim-thyme.fnl":
;; WARN: This file represents the recommended option values to be managed in
;; `.nvim-thyme.fnl` at `stdpath('config')`. Some of the option values are
;; different from the default ones.

(let [std-config (vim.fn.stdpath :config)
      std-fnl-dir? (vim.uv.fs_stat (vim.fs.joinpath std-config :fnl))
      use-lua-dir? (not std-fnl-dir?)]
  {:compiler-options {:correlate true
                      ;; Comment out below to enable `vim` APIs and any others in
                      ;; compile time.
                      ;; :compilerEnv _G
                      ;; Emphasize the error position with the pair of the strings.
                      :error-pinpoint ["|>>" "<<|"]}
   ;; The directory relative to `(stdpath :config)` to manage your Fennel modules
   ;; like you manage Lua modules under lua/. The value only affects non-macro
   ;; modules; for Fennel macros, arrange `macro-path` option instead.
   :fnl-dir (if use-lua-dir? :lua :fnl)
   ;; The path patterns for `fennel.macro-path` to find Fennel macro module
   ;; path. Relative path markers (`.`) are internally replaced with the paths on
   ;; &runtimepath filtered by the directories preceded by `?`, for example, in
   ;; `./fnl/?.fnl`.
   :macro-path (-> [:./fnl/?.fnlm
                    :./fnl/?/init.fnlm
                    :./fnl/?.fnl
                    :./fnl/?/init-macros.fnl
                    :./fnl/?/init.fnl
                    ;; NOTE: Only the last items can be `nil`s without errors.
                    (when use-lua-dir? (.. std-config :/lua/?.fnlm))
                    (when use-lua-dir? (.. std-config :/lua/?/init.fnlm))
                    (when use-lua-dir? (.. std-config :/lua/?.fnl))
                    (when use-lua-dir? (.. std-config :/lua/?/init-macros.fnl))
                    (when use-lua-dir? (.. std-config :/lua/?/init.fnl))]
                   (table.concat ";"))
   :max-rollbacks 5
   :notifier (fn [msg ...]
               (let [noisy-notifier (or (case (pcall require :fidget)
                                          (true mod) mod.notify)
                                        (case (pcall require :noice)
                                          (true mod) mod.notify)
                                        (case (pcall require :notify)
                                          (true mod) mod.notify)
                                        (case (pcall require :mini.notify)
                                          (true mod) (mod.make_notify))
                                        (case (pcall require :snacks)
                                          (true mod) (?. mod.notifier :notify))
                                        vim.notify)]
                 ;; Extract scope
                 (case (msg:match "^thyme%((.-)%): ")
                   :autocmd/watch
                   (noisy-notifier msg ...)
                   ;; You can suppress messages of specific scopes.
                   ;; scope (if (vim.endswith scope "rollback/mounted") nil
                   ;;           (vim.notify msg ...))
                   _
                   (vim.notify msg ...))))
   ;; Since the highlighting output rendering are unstable on the experimental
   ;; vim._extui feature on the nvim v0.12.0 nightly, you can disable
   ;; treesitter highlights and make nvim-thyme return plain text outputs
   ;; instead on the keymap and command features.
   :disable-treesitter-highlights false
   :command {;; Set it to nil to inherit the values from the root option.
             :compiler-options {:correlate false :error-pinpoint ["|>>" "<<|"]}
             :cmd-history {;; With parinfer integration and the options below,
                           ;; nvim-thyme will modify your command history with
                           ;; parinfer-ed command results for fennel wrapper
                           ;; Ex commands.
                           ;; "overwrite"|"append"|"ignore"
                           :method :overwrite
                           ;; trailing-parens only affects command history when
                           ;; the method option is set to either "overwrite" or
                           ;; "append".
                           ;; "omit"|"keep"
                           :trailing-parens :omit}}
   :keymap {:compiler-options {:correlate false :error-pinpoint ["|>>" "<<|"]}
            ;; NOTE: "x" for Visual mode. See `:mapmode-x` for more details.
            ;; NOTE: You can map the same keys for both normal and visual modes
            ;; in a sequential table `[:n :x]` as `vim.keymap.set` does.
            ;; :mappings {[:n :x] {:alternate-file "<LocalLeader>a"
            ;;                     :operator-echo-compile-string "<LocalLeader>s"
            ;;                     :operator-echo-eval "<LocalLeader>e"
            ;;                     :operator-echo-eval-compiler "<LocalLeader>c"
            ;;                     :operator-echo-macrodebug "<LocalLeader>m"}}
            ;; NOTE: You can map different operator keymaps between normal mode
            ;; and visual mode.
            :mappings {;; NOTE: "echo" versions will not add the outputs to the
                       ;; command history.
                       :n {:alternate-file :<LocalLeader>a
                           :operator-echo-compile-string :<LocalLeader>s
                           :operator-echo-eval :<LocalLeader>e
                           :operator-echo-eval-compiler :<LocalLeader>c
                           :operator-echo-macrodebug :<LocalLeader>m}
                       ;; NOTE: "print" versions will add the outputs to the
                       ;; command history.
                       :x {:operator-print-compile-string :<LocalLeader>s
                           :operator-print-eval :<LocalLeader>e
                           :operator-print-eval-compiler :<LocalLeader>c
                           :operator-print-macrodebug :<LocalLeader>m}}}
   :watch {:event [:BufWritePost :FileChangedShellPost]
           :pattern "*.{fnl,fnlm}"
           ;; NOTE: Available Strategies:
           ;; - "clear-all": clear all the Lua caches by nvim-thyme
           ;; - "clear": clear the cache of the module and its dependencies
           ;; - "recompile": recompile the module and its dependencies
           :strategy :recompile
           :macro-strategy :clear-all}})
``

## General configuration

Leader keys and a clipboard yank, set before any plugin loads.
[Languages](languages.mg) adds its REPL settings at the end.

``fennel:file="home/common/neovim/fnl/general_config.fnl":
(set vim.g.mapleader " ")
(set vim.g.maplocalleader ",")

(vim.keymap.set :n :<Leader>y "\"+y" {:desc "Yank to clipboard"})
(vim.keymap.set :v :<Leader>y "\"+y" {:desc "Yank to clipboard"})

<<languages:conjure>>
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

## Key binding macro

A macro for registering bindings with which-key, with a shorthand for groups
under a shared prefix. [Editing](editing.mg) uses it for the git hunk keys.

``fennel:file="home/common/neovim/fnl/macro/binds.fnl":
(fn group [name prefix binds icon]
  "Helper macro for group syntax - just returns as-is for binds macro to process"
  (if icon
      `(group ,name ,prefix ,binds ,icon)
      `(group ,name ,prefix ,binds)))

(fn binds [items]
  "Register key bindings with which-key in an ergonomic syntax.

  (binds [bind1 bind2 ...])

  Bind: [key action desc icon?]
    - key: which key to bind to
    - action: vim command string or fennel function
    - desc: shown in which-key
    - icon: (optional) shown in which-key

  Group bind:
    (group name prefix binds icon?)
    - name: group display name
    - prefix: key prefix like :<leader>h
    - binds: list of [bind]
    - icon: (optional) shown in which-key

  Examples:
    (binds [[:jj #(vim.cmd.stopinsert) \"Exit insert\"]
            [:ff #(find-files) \"Find files\"]
            (group \"Git hunks\" :<leader>h
                   [[:s #(stage-hunk) \"Stage\"]
                    [:r #(reset-hunk) \"Reset\"]])])

  This expands a wich-key add call:

  local which-key = require('which-key')
  which-key.add({
    { 'jj', function() vim.cmd.stopinsert() end, desc = 'Exit insert' },
    { 'ff', function() find-files() end, desc = 'Find files' },
    { '<leader>h', group = 'Git hunks' },
    { '<leader>hs', function() stage-hunk() end, desc = 'Stage' },
    { '<leader>hr', function() reset-hunk() end, desc = 'Reset' },
  })
  "
  (let [specs []]
    (each [_ item (ipairs items)]
      (if (and (list? item) (= (tostring (. item 1)) :group))
          ;; Process group - add group header then all group binds
          (let [[_ name prefix group-binds icon] item
                group-spec (if icon
                               `{1 ,prefix :group ,name :icon ,icon}
                               `{1 ,prefix :group ,name})]
            (table.insert specs group-spec)
            (each [_ [suffix action desc icon] (ipairs group-binds)]
              (let [full-key `(.. ,prefix ,suffix)
                    spec (if icon
                             `{1 ,full-key 2 ,action :desc ,desc :icon ,icon}
                             `{1 ,full-key 2 ,action :desc ,desc})]
                (table.insert specs spec))))
          ;; Process regular bind
          (let [[key action desc icon] item
                spec (if icon
                         `{1 ,key 2 ,action :desc ,desc :icon ,icon}
                         `{1 ,key 2 ,action :desc ,desc})]
            (table.insert specs spec))))
    `(let [wk# (require :which-key)]
       (wk#.add [,(unpack specs)]))))

{: binds : group}
``

## Plugins

Thyme itself, and plenary, which other plugins depend on.

``toml:name=rocks:
"nvim-thyme" = "1.6.1"
"plenary.nvim" = "scm"
``
