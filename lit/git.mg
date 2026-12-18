``attr:
title "Git"
kind "tool"
layer "home/common"
``

# Git

Git and the tools that sit on top of it. [Jujutsu](jujutsu.mg) works on the same
repositories.

## Module

``nix:file="home/common/git.nix":
{ pkgs, ... }: {
  programs = {
    git = {
      enable = true;
      lfs.enable = true;
      <<settings>>
      <<ignores>>
    };

    <<frontends>>
  };

  <<packages>>

}
``

## Settings

The commit address is GitHub's no-reply one, so the real address never lands in
a public history. The rest are small defaults: a first push sets its own
upstream, new repositories start on ``main``, a conflict shows the common
ancestor between the two sides (``diff3``), and moved lines get their own colour
in a diff instead of reading as a delete plus an add.

``nix:name=settings:
settings = {
  user.email = "bottd@users.noreply.github.com";
  push = {
    autoSetupRemote = true;
  };
  init.defaultBranch = "main";
  merge.conflictstyle = "diff3";
  diff.colorMoved = "default";
};
``

The global ignore list holds only what a machine leaves behind regardless of
project. Anything project-specific belongs in that project's ``.gitignore``.

``nix:name=ignores:
ignores = [
  ".DS_Store"
];
``

## Front ends

``lazygit`` is also what neovim opens on ``<leader>gg`` (through snacks, in
``home/common/neovim/fnl/plugins/snacks.fnl``), so enabling it here is what makes
that binding work. ``difftastic`` diffs by syntax tree rather than by line.

``nix:name=frontends:
lazygit.enable = true;

difftastic = {
  enable = true;
};
``

## Packages

``gh`` is the GitHub CLI, and ``git-filter-repo`` is there for the rare history
rewrite.

``nix:name=packages:
home.packages = with pkgs; [
  gh
  git-filter-repo
];
``
