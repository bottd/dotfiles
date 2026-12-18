``attr:
title "Languages"
kind "bundle"
tool "neovim"
layer "home/common"
``

# Languages

Language servers, formatting, and the plugins that exist for one language, for
[Neovim](neovim.mg).

## LSP

Diagnostics stay out of the text until asked for: ``gl`` opens a float, and
``<leader>ml`` toggles virtual lines. The usual buffer keys are set when a server
attaches. Every server gets blink's capabilities (see
[Completion](completion.mg)), and a host can add servers through
``vim.g.dotfiles_extra_lsp_servers``.

``fennel:file="home/common/neovim/fnl/plugins/lsp.fnl":
(local blink (require :blink.cmp))
(local wk (require :which-key))
; virtual_lines is built in since nvim 0.11 (upstreamed lsp_lines.nvim)
(fn toggle-virtual-lines []
  (let [on (. (vim.diagnostic.config) :virtual_lines)]
    (vim.diagnostic.config {:virtual_lines (not on)})))

(wk.add [{1 :<leader>m :desc :Meta}
         {1 :<leader>ml 2 toggle-virtual-lines :desc "Toggle Lsp Info"}])

(vim.keymap.set :n :gl vim.diagnostic.open_float)
(vim.keymap.set :n "[d" #(vim.diagnostic.jump {:count -1 :float true}))
(vim.keymap.set :n "]d" #(vim.diagnostic.jump {:count 1 :float true}))

(vim.api.nvim_create_autocmd :LspAttach
                             {:desc "LSP Actions"
                              :callback (fn [event]
                                          (let [opts {:buffer event.buf}]
                                            (vim.keymap.set :n :K
                                                            vim.lsp.buf.hover
                                                            opts)
                                            (vim.keymap.set :n :gd
                                                            vim.lsp.buf.definition
                                                            opts)
                                            (vim.keymap.set :n :gD
                                                            vim.lsp.buf.declaration
                                                            opts)
                                            (vim.keymap.set :n :gi
                                                            vim.lsp.buf.implementation
                                                            opts)
                                            (vim.keymap.set :n :go
                                                            vim.lsp.buf.type_definition
                                                            opts)
                                            (vim.keymap.set :n :gr
                                                            vim.lsp.buf.references
                                                            opts)
                                            (vim.keymap.set :n :gs
                                                            vim.lsp.buf.signature_help
                                                            opts)
                                            (vim.keymap.set :n :<F2>
                                                            vim.lsp.buf.rename
                                                            opts)
                                            (vim.keymap.set :n :<F4>
                                                            vim.lsp.buf.code_action
                                                            opts)))})

;; Set blink.cmp capabilities for all LSP servers
(vim.lsp.config "*" {:capabilities (blink.get_lsp_capabilities)})

;; Server configs in lsp dir
(local servers [:lua_ls :janet_lsp :nixd])

(vim.list_extend servers (or vim.g.dotfiles_extra_lsp_servers []))

(vim.lsp.enable servers)

(vim.diagnostic.config {:virtual_text false :virtual_lines false})
``

### Server configurations

Neovim reads a server's settings from ``lsp/<name>.lua``. The static ones are
plain files, linked as a directory.

``nix:name=nix-files:
".config/nvim/lsp" = {
  source = ./lsp;
  recursive = true;
};
``

``lua:file="home/common/neovim/lsp/lua_ls.lua":
return {
	settings = {
		Lua = {
			diagnostics = { globals = { "vim" } },
			workspace = { checkThirdParty = false },
			telemetry = { enable = false },
		},
	},
}
``

``lua:file="home/common/neovim/lsp/clojure_lsp.lua":
return {
	filetypes = { "clojure", "edn", "clojurescript", "clojurec" },
	settings = {
		clojure_lsp = {
			lint = { level = "on" },
		},
	},
}
``

### nixd

nixd's configuration depends on the host, so nix writes it. It points the
server at this flake's own configuration for the host, which is what gives
option completion for NixOS or nix-darwin and for home-manager. A standalone
home-manager profile has no checkout to read, so it uses the flake in the
store.

``nix:file="home/common/neovim/nixd.nix":
{
  config,
  inputs,
  host,
  lib,
  pkgs,
  ...
}:
let
  homeOnly = host.format == "home-manager";
  configurationType =
    if homeOnly then
      "homeConfigurations"
    else if host.format == "nixos" then
      "nixosConfigurations"
    else
      "darwinConfigurations";
  flakePath = if homeOnly then toString inputs.self else "${config.home.homeDirectory}/dotfiles";
  flake = "(builtins.getFlake ${builtins.toJSON flakePath})";
  hostConfig = "${flake}.${configurationType}.${builtins.toJSON host.hostName}";
  settings = {
    cmd = [ (lib.getExe pkgs.nixd) ];
    filetypes = [ "nix" ];
    root_markers = [
      "flake.nix"
      ".git"
    ];
    settings.nixd = {
      nixpkgs.expr = "${hostConfig}.pkgs";
      formatting.command = [ (lib.getExe pkgs.nixfmt) ];
      options =
        if homeOnly then
          {
            home-manager.expr = "${hostConfig}.options";
          }
        else
          {
            ${host.format}.expr = "${hostConfig}.options";
            home-manager.expr = "${hostConfig}.options.home-manager.users.type.getSubOptions []";
          };
    };
  };
in
{
  home.file.".config/nvim/lsp/nixd.lua".text = ''
    return vim.json.decode([==[${builtins.toJSON settings}]==])
  '';
}
``

## Formatting

Conform formats on save. ``*`` applies to every filetype, so treefmt runs
whenever the file sits under a ``flake.nix``, alongside the formatter listed for
the language. A filetype with no formatter available falls back to the LSP.

``fennel:file="home/common/neovim/fnl/plugins/conform.fnl":
(local conform (require :conform))
(local util (require :conform.util))

(conform.setup {:format_on_save {:timeout_ms 500 :lsp_format :fallback}
                :formatters_by_ft {:* [:treefmt]
                                   :lua [:stylua]
                                   :rust [:rustfmt]
                                   :toml [:taplo]
                                   :fennel [:fnlfmt]
                                   :clojure [:cljfmt]
                                   :janet [:janet-format]
                                   :css [:prettierd]
                                   :html [:prettierd]
                                   :json [:prettierd]
                                   :svelte [:prettierd]
                                   :javascript [:prettierd]
                                   :typescript [:prettierd]
                                   :typescriptreact [:prettierd]}
                :formatters {:treefmt {:command :treefmt
                                       :stdin true
                                       :args [:--stdin :$FILENAME]
                                       :cwd (util.root_file [:flake.nix])
                                       :condition (fn [self ctx]
                                                    (?. (vim.fs.find [:flake.nix]
                                                                     {:path ctx.filename
                                                                      :upward true})
                                                        1))}}})
``

## Rust

``fennel:file="home/common/neovim/fnl/plugins/rustaceanvim.fnl":
(local blink (require :blink.cmp))

(set vim.g.rustaceanvim
     {:server {:default_settings {:rust-analyzer {:check {:command :clippy}}}
               :capabilities (blink.get_lsp_capabilities)}})
``

## Java

``fennel:file="home/common/neovim/fnl/plugins/java.fnl":
(local java (require :java))

(java.setup {:jdk {:auto_install false} :spring_boot_tools {:enable false}})

(vim.lsp.enable :jdtls)
``

## Plugins

``toml:name=rocks:
"nvim-lspconfig" = "2.12.0"
"nvim-dap" = "0.10.0"
"conform.nvim" = "9.1.0"

# Was desktop-only via rocks.toml `import`; lux has no import, so every host
# gets them. Harmless where rust-analyzer/jdtls aren't installed.
"rustaceanvim" = "9.2.2"
``

``toml:name=git:
[dependencies."nvim-java"]
git = "nvim-java/nvim-java"
version = "v4.1.2"

[dependencies."lazydev.nvim"]
git = "folke/lazydev.nvim"
version = "v1.10.0"
``
