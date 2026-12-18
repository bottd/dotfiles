``attr:
title "Filetypes"
kind "bundle"
tool "neovim"
layer "home/common"
``

# Filetypes

Filetype detection and per-filetype settings for [Neovim](neovim.mg).

## Detection

``fennel:file="home/common/neovim/after/ftdetect/babashka.fnl":
;; Set .bb files to use clojure filetype and treesitter
(vim.filetype.add {:extension {:bb :clojure}})
``

``fennel:file="home/common/neovim/after/ftdetect/mg.fnl":
(vim.filetype.add {:extension {:mg :mog}})
``

## Settings

Markdown is prose, so it gets spelling, soft wrapping and no line numbers.

``fennel:file="home/common/neovim/after/ftplugin/markdown.fnl":
(set vim.opt_local.spell true)
(set vim.opt_local.conceallevel 3)
(set vim.opt_local.number false)
(set vim.opt_local.linebreak true)
(set vim.opt_local.breakindent true)
``

``fennel:file="home/common/neovim/after/ftplugin/mog.fnl":
(set vim.opt_local.colorcolumn :72)
``

## Compiling

Neovim only sources ``ftdetect`` and ``ftplugin`` files written in Vim script or
Lua, and it does so without going through thyme. These Fennel files are
therefore compiled when the profile is built, and the compiled tree is what
gets linked into place.

``nix:name=nix-let:
# nvim sources ftdetect/ftplugin as *.{vim,lua} only, so the fnl sources get
# compiled here rather than at runtime. A syntax error fails the switch.
afterCompiled = pkgs.callPackage ./compile-after.nix { };
``

``nix:name=nix-files:
".config/nvim/after" = {
  source = afterCompiled;
  recursive = true;
};
``

The derivation runs a small Janet script over ``after/``.

``nix:file="home/common/neovim/compile-after.nix":
{
  lib,
  callPackage,
  luajitPackages,
  runCommand,
}:
let
  writeJanet = callPackage ../../../lib/writeJanet.nix { };
  compiler = writeJanet "compile-after" { runtimeInputs = [ luajitPackages.fennel ]; } (
    builtins.readFile ./compile-after.janet
  );
in
runCommand "nvim-after" { } ''
  ${lib.getExe compiler} ${./after} $out
''
``

The script mirrors the directory, writing a ``.lua`` for every ``.fnl``.

``janet:file="home/common/neovim/compile-after.janet":
(import spork/misc)
(import spork/path)
(import spork/sh)

(defn main [script src out]
  (defn walk [dir]
    (each name (os/dir dir)
      (unless (string/has-prefix? "." name)
        (def source (path/join dir name))
        (if (= :directory (os/lstat source :mode))
          (walk source)
          (when (string/has-suffix? ".fnl" name)
            (def relative (path/relpath src source))
            (def target (path/join out (string (misc/trim-suffix ".fnl" relative) ".lua")))
            (sh/create-dirs (path/dirname target))
            (with [output (file/open target :w)]
              (os/execute ["fennel" "--compile" source] :px {:out output})))))))
  (walk src))
``
