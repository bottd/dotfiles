``attr:
title "Literate dotfiles"
kind "note"
``

# Literate dotfiles

The documents in ``lit/`` are the source for the files they declare. There is one
document per *tool*, and it holds everything about that tool. From there it
tangles outwards into the file structure: a single module, a whole directory,
or modules spread across ``system/``, ``home/`` and ``scripts/``.

## The base

Every document says what it is in its ``attr`` block, which makes ``lit/`` something
to query as well as read:

- ``kind``: ``tool`` for a document that owns files, ``bundle`` for one part of a
  bigger tool, ``note`` for one that only explains (this one, and [Nix](nix.mg))
- ``tool``: on a bundle, the tool it belongs to
- ``layer``: a directory of the flake the tool tangles into. A tool in several
  layers repeats the line, one ``layer`` each, because a query's ``val()`` reads
  only the first value on a line.

``sh:name=queries:
mog query 'top() > kind[val() = tool]' lit/
mog query 'top() > layer[val() = "home/common"]' lit/
mog query 'top() > tool[val() = neovim]' lit/
``

The first lists every tool, the second everything with a module in
``home/common``, and the third the bundles that make up neovim.

## Bundles

A configuration too big for one document gets a directory, and is split by
*bundle*: a group of plugins or settings that do one job together.
[Neovim](neovim/neovim.mg) is the example. The document named after the tool is
its core and lists the bundles.

A file that several bundles add to is declared once, as a skeleton, by the
document that owns its shape. Each bundle keeps its own lines in a named block,
and the skeleton pulls it in at the place it belongs:

``text:
<<completion:git>>
``

That is how ``lux.toml`` and neovim's ``default.nix`` are put together.

The document in a reference is a path from the document it is written in, the
way a link is, because everything here is tangled with ``--qualify path``. A
bundle reaches its neighbour as ``completion`` and a document one level up as
``"../nix"``, quoted because of the slash. Two tools can each have an
``editing.mg`` without meeting.

Regrouping a shared file by bundle reorders it, which is an edit and not a
port. Tangle it, then compare the old and new file by parsing them, and read
the diff for comments, which a parser doesn't see.

## Tangling

From the repository root:

``sh:name=tangle:
mweb tangle --no-header --qualify path lit/
``

To check without writing:

``sh:name=check:
mweb check --no-header --qualify path lit/
mog check lit/
``

``mweb check`` checks the documents as code. It fails on a reference that does
not resolve, a generated file that was edited by hand (``drift``, with the
first changed line), and a declared file that was never generated (``missing``).
``mog check`` checks the same documents as notes: links and metadata. Give
``mweb check`` the same ``--no-header`` and ``--qualify`` as the tangle, or every
file reads as drifted and the references between directories don't resolve.

Generated files stay committed at their usual paths. A git flake only sees
tracked files, and mweb is not a flake input, so nix never runs the tangler.
To nix, a tangled file is just a file.

``--no-header`` keeps each tangled file byte-identical to the file it replaced,
which is what makes the empty-diff check below work. The banners themselves are
safe in every language used here (Janet gets ``#``, KDL ``//``), so switching
them on is one deliberate commit whenever it's wanted.

Re-tangling rewrites only files whose contents changed and lists just those, so
a run that prints nothing means everything is current.

## Porting a file

1. Look for anything mweb would read as its own syntax:
   ``git grep -n '<<' -- FILE``, since a line mixing a reference with other text is
   a tangle error, and lines starting with two backticks, which close a block.
2. Write the document, with ``kind "tool"`` and its ``layer``. Start a nix module
   from a template in [Nix](nix.mg) when one reproduces the file. Split a file
   into named blocks only where the prose has something to say about the piece.
3. Run the check above. The file being ported is still the
   original, so a pass means the document reproduces it byte for byte: nothing
   changed, and there's no host to evaluate. A ``drift`` names the first line
   that differs. Nothing needs tangling for a port at all.
4. Because the output matches what was already there, it is already
   treefmt-clean. Edit code in the document, never in the generated file, and
   re-run treefmt on the output after an edit, then copy any reformat back into
   the document.

## How blocks join

- Blocks sharing a ``file=`` or a ``name=`` run together with **no** blank line
  between them.
- A heading reference (``<<#:Startup>>``) puts a blank line between the blocks it
  gathers.

Pick whichever reproduces the original spacing. The empty diff in step 3 catches
it when you pick wrong.

## Not ported

Machine-written files stay as they are: ``flake.lock``,
``hosts/*/hardware-configuration.nix``, glide's ``glide.d.ts``, the claude
``settings.json``, the seo ``package-lock.json``, images and patches.

## Ported

- [Zsh](zsh.mg): ``home/common/zsh.nix``
- [Tailscale](tailscale.mg): four modules across ``system/`` and ``home/``
- [Git](git.mg): ``home/common/git.nix``
- [Jujutsu](jujutsu.mg): ``home/common/jujutsu.nix``
- [Starship](starship.mg): ``home/common/starship/default.nix``
- [Zoxide](zoxide.mg): ``home/common/zoxide.nix``
- [Direnv](direnv.mg): ``home/common/direnv.nix``
- [CLI tools](cli.mg): ``home/common/cli.nix``
- [Ghostty](ghostty.mg): ``home/common/ghostty.nix``
- [Zellij](zellij.mg): ``home/common/zellij.nix``
- [Syncthing](syncthing.mg): the mesh in ``lib/``, the workstation module, and
  the flake output
- [Glide](glide/glide.mg): ``home/common/browser.nix`` and ``home/common/glide/``,
  in three documents
- [Stylix](stylix.mg): the scheme function in ``lib/`` and the system, home and
  Linux modules
- [Dither Press](dither-press.mg): ``home/common/dither-press.nix``,
  ``outputs/press-palettes.nix``
- [Discord](discord/discord.mg): ``home/linux/equibop/`` and
  ``scripts/discord-ramp.janet``, in three documents
- [Steam](games/steam.mg), [Counter-Strike](games/counter-strike.mg),
  [Deadlock](games/deadlock.mg): ``home/linux/games/``
- [Journal](journal.mg): ``home/linux/journal.nix``
- [mpv](mpv.mg): ``home/linux/mpv/``
- [Spotify](spotify.mg): ``home/linux/spicetify.nix``
- [Tresorit](tresorit.mg): ``home/linux/tresorit.nix`` and its install script
- [Desktop applications](desktop-apps.mg): ``home/linux/desktop.nix``
- [Bitwarden](bitwarden.mg): ``home/desktop/bitwarden.nix``
- [Emacs](emacs.mg): ``home/desktop/emacs.nix``
- [Koa](koa.mg): ``home/desktop/koa/``
- [Toolchains](toolchains.mg): ``home/desktop/language.nix``
- [AI tools](ai/ai.mg): ``home/desktop/ai/``, in five documents
- [Neovim](neovim/neovim.mg): everything under ``home/common/neovim/`` and
  ``home/desktop/neovim/``, in twelve documents. ``lux.toml`` was regrouped by bundle, so it is the one file that is
  not byte-identical to what it replaced. It parses to the same TOML.
