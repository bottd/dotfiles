``attr:
title "Direnv"
kind "tool"
layer "home/common"
``

# Direnv

Direnv loads a project's ``.envrc`` on ``cd``. This repository has one, which is
how its dev shell appears on entering the checkout.

``nix:file="home/common/direnv.nix":
<<nix:plain>>(direnv:module)
``

``nix-direnv`` caches the evaluated shell so that it loads at once after the
first time. ``silent`` drops the list of exported variables that direnv would
otherwise print on every load.

``nix:name=module:
programs = {
  direnv = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
    silent = true;
  };
};
``
