``attr:
title "Zoxide"
kind "tool"
layer "home/common"
``

# Zoxide

Zoxide remembers the directories that get visited and adds ``z`` to jump back to
one by a fragment of its name. It hooks into [Zsh](zsh.mg).

``nix:file="home/common/zoxide.nix":
<<nix:bare>>(zoxide:module)
``

``nix:name=module:
programs.zoxide = {
  enable = true;
  enableZshIntegration = true;
};
``
