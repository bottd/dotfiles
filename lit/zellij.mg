``attr:
title "Zellij"
kind "tool"
layer "home/common"
``

# Zellij

The terminal multiplexer, from the unstable package set. It copies to the system
clipboard, which on Wayland needs ``wl-clipboard`` installed and on macOS uses
``pbcopy``. A host with no desktop gets neither.

## Module

``nix:file="home/common/zellij.nix":
{
  pkgs,
  lib,
  nixpkgs-unstable,
  features,
  ...
}:
{
  # Wayland desktops only; macOS has pbcopy.
  home.packages = lib.optional (
    features.desktopEnvironment != null && features.desktopEnvironment != "macos"
  ) pkgs.wl-clipboard;

  programs.zellij = {
    enable = true;
    package = nixpkgs-unstable.zellij;

    settings = {
      theme = "default";
      default_shell = "zsh";
      mouse_mode = true;
      # Square pane frames to match niri's trimmed window corners.
      ui.pane_frames.rounded_corners = false;
      show_startup_tips = false;
      show_release_notes = false;
      copy_clipboard = "system";
      <<keybinds>>
    }
    // lib.optionalAttrs (features.desktopEnvironment != null) {
      copy_command = if pkgs.stdenv.hostPlatform.isLinux then "wl-copy" else "pbcopy";
    };
  };
}
``

## Keys

One prefix key, as in tmux. From locked mode, where every key goes through to
the program inside, ``Ctrl a`` switches to the tmux-style mode. The same key, or
``Esc``, locks it again.

``nix:name=keybinds:
keybinds = {
  "locked" = {
    "bind \"Ctrl a\"" = {
      SwitchToMode = "tmux";
    };
  };
  "tmux" = {
    "bind \"Ctrl a\"" = {
      SwitchToMode = "locked";
    };
    "bind \"Esc\"" = {
      SwitchToMode = "locked";
    };
  };
};
``
