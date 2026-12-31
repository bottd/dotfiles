{
  config,
  features,
  lib,
  ...
}:
# Noctalia: the bar, launcher, notifications, level popups, lock screen, idle
# timers and polkit agent around niri. Stylix supplies the palette; this only
# squares it off to Dither Press (DESIGN.md). The build runs
# `noctalia config validate` on the result.
let
  press = config.lib.ditherPress;
  # The bar doesn't follow ui_scale.
  scale = press.sizes.font / 12.0;
  keyline = {
    border_color = "on_surface";
    border_width = 2;
  };
in
{
  programs.noctalia = {
    enable = true;
    systemd.enable = true;

    # The accent is the plate, not Stylix's blue. Stylix fills `dark` from
    # whichever polarity is active, and Noctalia uses it for both modes.
    customPalettes.stylix.dark = {
      mPrimary = lib.mkForce press.colors.plate;
      # One accent only: Stylix's second is a pink.
      mSecondary = lib.mkForce press.colors.muted;
      mOnSurface = lib.mkForce press.colors.ink;
      mHover = lib.mkForce press.colors.hover;
      mOnHover = lib.mkForce press.colors.ink;
    };

    # mkDefault marks what hosts override.
    settings = {
      accessibility.ui_scale = scale;

      shell = {
        corner_radius_scale = 0;
        font_family = lib.mkForce press.font;
        polkit_agent = true;
        # Its "Get Started" would write a built-in palette over this one.
        setup_wizard_enabled = false;
        animation.enabled = features.animations;
        panel = keyline // {
          shadow = false;
        };
      };
      notification = keyline;
      osd = keyline;

      # swaybg draws it (./niri.nix): Noctalia can't declare one per monitor.
      wallpaper.enabled = false;
      lockscreen = {
        wallpaper = lib.mkDefault "${../../assets/wallpapers/autumn-river.png}";
        blur_intensity = 0;
        transition = lib.optional features.animations "pixel";
      };

      bar.main = {
        enabled = lib.mkDefault true;
        position = "bottom";
        inherit scale;
        thickness = builtins.floor (34 * scale);
        margin_ends = 0;
        margin_edge = 0;
        radius = 0;
        capsule_radius = 0;
        concave_edge_corners = false;
        shadow = false;
        start = [
          "launcher"
          "workspaces"
        ];
        center = [ "clock" ];
        end = [
          "media"
          "tray"
          "notifications"
          "network"
          "bluetooth"
          "volume"
          "battery"
          "control-center"
          "session"
        ];
      };

      idle.behavior = {
        lock = {
          action = "lock";
          timeout = 600;
          enabled = lib.mkDefault true;
        };
        screen-off = {
          action = "screen_off";
          timeout = 660;
          enabled = lib.mkDefault true;
        };
      };
    };
  };
}
