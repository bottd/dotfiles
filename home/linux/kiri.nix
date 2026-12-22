{
  config,
  features,
  lib,
  pkgs,
  ...
}:
# Kiri's keys, layout and theme. Kiri has no declarative config of its own, but
# ships an importer (niri2kiri) for niri-style KDL, which kiri-setup runs at
# every Plasma login (./plasma.nix). Nothing here needs niri installed.
#
# Only what the importer maps belongs here: program shortcuts are in
# ./plasma.nix, and displays, input devices and screenshots are Plasma's.
let
  inherit (config.lib.ditherPress) colors;
  cfg = config.kiri;
in
{
  options.kiri = {
    settings = lib.mkOption {
      inherit (pkgs.formats.json { }) type;
      default = { };
      description = ''
        Kiri settings, rendered with home-manager's toKDL: `{ }` is a bare
        node, `_props` holds a node's properties, and null leaves a node out.
      '';
    };

    configFile = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      default = pkgs.writeText "kiri.kdl" (
        lib.hm.generators.toKDL { } (lib.filterAttrsRecursive (_: v: v != null) cfg.settings)
      );
      description = "The settings as the KDL file kiri-setup imports.";
    };
  };

  # mkDefault marks what hosts override (hosts/pocket/home.nix,
  # hosts/eink/home.nix).
  config.kiri.settings = {
    # Kiri hides tiled windows' titlebars.
    prefer-no-csd = { };
    hotkey-overlay.skip-at-startup = { };

    input = {
      focus-follows-mouse._props.max-scroll-amount = "0%";
      warp-mouse-to-focus = lib.mkDefault { };
    };

    animations =
      if features.animations then
        {
          window-open = {
            duration-ms = 260;
            curve = "ease-out-cubic";
          };
          window-close = {
            duration-ms = 200;
            curve = "ease-out-quad";
          };
        }
      else
        { off = { }; };

    layout = {
      # Room for the 8px plate offset without it touching the next column.
      gaps = lib.mkDefault 16;
      center-focused-column = "never";
      background-color = lib.mkDefault colors.paper;
      preset-column-widths._children = map (proportion: { inherit proportion; }) [
        0.33333
        0.5
        0.66667
        1.0
      ];
      # Open full width: no half-empty screen with a lone window. Meta+R
      # cycles down to ⅓/½/⅔ when tiling two side by side.
      default-column-width.proportion = 1.0;

      # Focus is carried twice: an ink keyline and the accent plate printed
      # off-register behind it.
      focus-ring.off = { };
      border = {
        # Kiri draws no border without it.
        on = { };
        # 4, not 2: a 2px keyline disappeared against the dithered wallpaper
        # on the 1440p panels.
        width = 4;
        active-color = colors.ink;
        inactive-color = lib.mkDefault colors.hover;
        urgent-color = colors.danger;
      };
      shadow = {
        on = { };
        offset._props = {
          x = 8;
          y = 8;
        };
        softness = 0;
        spread = 0;
        draw-behind-window = false;
        color = colors.plate;
        inactive-color = "${colors.rule}55";
      };

      insert-hint.color = "${colors.plate}80";
      tab-indicator = {
        width = 4;
        gap = 4;
        gaps-between-tabs = 0;
        length._props.total-proportion = 0.5;
        position = "left";
        corner-radius = 0;
        active-color = colors.plate;
        inactive-color = colors.rule;
        urgent-color = colors.danger;
      };
    };

    # Overview stacks workspaces like proofs on the drying rack.
    overview = {
      backdrop-color = colors.surface;
      workspace-shadow = {
        offset._props = {
          x = 10;
          y = 10;
        };
        softness = 0;
        spread = 0;
        color = "${colors.ink}30";
      };
    };

    binds = {
      "Mod+Shift+Slash".show-hotkey-overlay = { };
      "Mod+Q".close-window = { };

      # Focus (vim keys)
      "Mod+H".focus-column-left = { };
      "Mod+L".focus-column-right = { };
      "Mod+J".focus-window-down = { };
      "Mod+K".focus-window-up = { };
      "Mod+Home".focus-column-first = { };
      "Mod+End".focus-column-last = { };
      "Mod+U".focus-workspace-down = { };
      "Mod+I".focus-workspace-up = { };

      # Move
      "Mod+Shift+H".move-column-left = { };
      "Mod+Shift+L".move-column-right = { };
      "Mod+Shift+J".move-window-down = { };
      "Mod+Shift+K".move-window-up = { };

      # Monitors (desktop is dual-head)
      "Mod+Ctrl+H".focus-monitor-left = { };
      "Mod+Ctrl+L".focus-monitor-right = { };
      "Mod+Shift+Ctrl+H".move-window-to-monitor-left = { };
      "Mod+Shift+Ctrl+L".move-window-to-monitor-right = { };

      # Sizing / layout
      "Mod+F".maximize-column = { };
      "Mod+Shift+F".fullscreen-window = { };
      "Mod+C".center-column = { };
      "Mod+R".switch-preset-column-width = { };
      "Mod+Minus".set-column-width = "-10%";
      "Mod+Equal".set-column-width = "+10%";
      "Mod+Comma".consume-window-into-column = { };
      "Mod+Period".expel-window-from-column = { };
      "Mod+Tab".switch-focus-between-floating-and-tiling = { };
      "Mod+Shift+Space".toggle-window-floating = { };
    }
    # Workspaces: Meta+N focuses, Meta+Shift+N moves.
    // lib.mergeAttrsList (
      map (n: {
        "Mod+${toString n}".focus-workspace = n;
        "Mod+Shift+${toString n}".move-column-to-workspace = n;
      }) (lib.range 1 9)
    );
  };
}
