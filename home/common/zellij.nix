{
  pkgs,
  lib,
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

    settings = {
      theme = "default";
      default_shell = "zsh";
      mouse_mode = true;
      # Square pane frames to match the trimmed window corners.
      ui.pane_frames.rounded_corners = false;
      show_startup_tips = false;
      show_release_notes = false;
      copy_clipboard = "system";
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
    }
    // lib.optionalAttrs (features.desktopEnvironment != null) {
      copy_command = if pkgs.stdenv.hostPlatform.isLinux then "wl-copy" else "pbcopy";
    };
  };
}
