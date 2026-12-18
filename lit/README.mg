``attr:
title "Literate dotfiles"
``

# Literate dotfiles

The documents in ``lit/`` are the source for the files they declare. Each one
explains a *concern* rather than a file: one document can emit modules across
``system/``, ``home/`` and ``scripts/`` when they only make sense together.

## Tangling

From the repository root:

``sh:name=tangle:
mweb tangle --no-header lit/
``

To check without writing:

``sh:name=check:
mweb check --no-header lit/
mog check lit/
``

``mweb check`` checks the documents as code. It fails on a reference that does
not resolve, a generated file that was edited by hand (``drift``, with the
first changed line), and a declared file that was never generated (``missing``).
``mog check`` checks the same documents as notes: links and metadata. Give
``mweb check`` the same ``--no-header`` as the tangle, or every file reads as
drifted.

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
2. Write the document. Split a file into named blocks only where the prose has
   something to say about the piece.
3. Run ``mweb check --no-header lit/``. The file being ported is still the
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
``hosts/*/hardware-configuration.nix``, the claude ``settings.json``, images and
patches.

## Ported

- [Zsh](zsh.mg): ``home/common/zsh.nix``
- [Tailscale](tailscale.mg): four modules across ``system/`` and ``home/``
