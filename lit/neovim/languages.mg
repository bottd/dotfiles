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

## Janet

Janet gets a REPL through conjure and a language server, which is built here
from source.

``fennel:name=conjure:
(tset vim.g "conjure#filetypes" [:janet])

(tset vim.g "conjure#filetype#janet" :conjure.client.janet.stdio)
``

``nix:name=nix-let:
spork = pkgs.callPackage ../../../packages/janet/spork.nix { };
janet-lsp = pkgs.callPackage ./janet/janet-lsp.nix { inherit spork; };
``

``nix:name=nix-packages:
# janet
janet
spork
janet-lsp
``

The build edits the upstream source in three places and then proves the result
works by doing an LSP handshake in the install check.

``nix:file="home/common/neovim/janet/janet-lsp.nix":
{
  lib,
  stdenv,
  fetchFromGitHub,
  git,
  janet,
  jpm,
  spork,
}:

let
  cmd = fetchFromGitHub {
    owner = "CFiggers";
    repo = "cmd";
    rev = "b0a34d6e854578bd672d43303e80b9777af08b42";
    hash = "sha256-Kkwde3hHgbi8aj9ud6rOh13KWVxdNCNY4zXnDVj7uzA=";
  };

  judge = fetchFromGitHub {
    owner = "CFiggers";
    repo = "judge";
    rev = "1d329cb3a7384c3ff0f6232e60d81aa9db3a5440";
    hash = "sha256-iR7bCEVvJK3lF9m4hXJhQ4JRnhvcGjgBrWuWIiYT7dg=";
  };
in

stdenv.mkDerivation (finalAttrs: {
  pname = "janet-lsp";
  version = "0.0.13";

  src = fetchFromGitHub {
    owner = "CFiggers";
    repo = "janet-lsp";
    rev = "v${finalAttrs.version}";
    hash = "sha256-lJzTQmjQyyWq+HYEInJuPdcxUwz+KybI5jl0pj9jtIs=";
  };

  nativeBuildInputs = [
    janet
    jpm
  ];
  buildInputs = [ janet ];

  dontConfigure = true;

  postPatch = ''
    substituteInPlace libs/jayson.janet \
      --replace-fail '(some (+ :0to31 :backslash :quote :one-byte :multi-byte))' \
                     '(any (+ :0to31 :backslash :quote :one-byte :multi-byte))'

    substituteInPlace src/main.janet \
      --replace-fail '["git" "rev-parse" "--short" "HEAD"] :xp' \
                     '["${lib.getExe' git "git"}" "rev-parse" "--short" "HEAD"] :p'

    sed -i '1i #!${lib.getExe' janet "janet"}' src/janet-lsp
  '';

  installPhase = ''
    runHook preInstall

    tree=$out/share/janet-lsp

    mkdir -p "$tree/lib"
    cp -R --no-preserve=mode,ownership ${spork}/lib/. "$tree/lib/"

    for dep in ${cmd} ${judge}; do
      cp -R --no-preserve=mode,ownership "$dep" ./jpm-dep
      (cd ./jpm-dep && jpm --offline --tree="$tree" install)
      rm -rf ./jpm-dep
    done

    jpm --offline --tree="$tree" install

    mkdir -p $out/bin
    mv "$tree/bin/janet-lsp" $out/bin/janet-lsp
    rm -rf "$tree/bin" "$tree/man"

    runHook postInstall
  '';

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    (cd / && $out/bin/janet-lsp --version)

    init='{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"processId":null,"rootUri":null,"capabilities":{}}}'
    printf 'Content-Length: %d\r\n\r\n%s' "''${#init}" "$init" \
      | timeout 120 $out/bin/janet-lsp --stdio > handshake.json || true
    grep -q '"capabilities"' handshake.json

    runHook postInstallCheck
  '';

  meta = {
    description = "Language Server Protocol implementation for the Janet programming language";
    homepage = "https://github.com/CFiggers/janet-lsp";
    license = lib.licenses.mit;
    mainProgram = "janet-lsp";
    platforms = lib.platforms.unix;
  };
})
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

[dependencies."conjure"]
git = "Olical/conjure"
version = "v4.60.0"
``
