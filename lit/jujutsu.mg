``attr:
title "Jujutsu"
kind "tool"
layer "home/common"
``

# Jujutsu

Jujutsu works on the same repositories as [Git](git.mg), through its git
backend.

``nix:file="home/common/jujutsu.nix":
<<nix:plain>>(jujutsu:module)
``

``auto-local-bookmark`` makes a local bookmark for every remote one it fetches,
so a remote branch is there to work on without creating its bookmark by hand.

``nix:name=module:
programs.jujutsu = {
  enable = true;
  settings = {
    git = {
      auto-local-bookmark = true;
    };
  };
};
``
