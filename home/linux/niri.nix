{
  config,
  features,
  inputs,
  lib,
  pkgs,
  ...
}:
# niri's keys, layout and theme, rendered to KDL by home-manager and validated
# at build time: `{ }` is a bare node, `_props` holds a node's properties,
# `_args` its arguments and `_children` repeated nodes. The session itself is
# system/nixOS/niri.nix; hosts add their outputs in hosts/*/home.nix.
let
  inherit (config.lib.ditherPress) colors;
  inherit (config.niri) wallpapers;

  shaders = import ./shaders.nix {
    inherit lib;
    inherit (colors) plate;
  };

  noctalia = args: {
    spawn = [
      "noctalia"
      "msg"
    ]
    ++ args;
  };
  withProps = props: action: action // { _props = (action._props or { }) // props; };
  whenLocked = withProps { allow-when-locked = true; };
  # niri repeats a held bind by default: fine for sizes and levels, not for
  # closing windows or for toggles.
  once = withProps { repeat = false; };

  # rfkill soft-blocks every radio via /dev/rfkill's uaccess ACL, no root
  # needed. `-o SOFT` drops the hardware-block column, which reads "unblocked"
  # even while a radio is soft-blocked.
  airplaneToggle.spawn-sh = "if LC_ALL=C rfkill -n -o SOFT | grep -q unblocked; then rfkill block all; else rfkill unblock all; fi";
in
{
  options.niri.wallpapers = lib.mkOption {
    type = lib.types.attrsOf lib.types.path;
    default = { };
    description = "Wallpaper per output name, `*` for the rest; empty draws none.";
  };

  config = {
    niri.wallpapers = lib.mkIf features.desktopApps {
      "*" = ../../assets/wallpapers/autumn-river.png;
    };

    home.packages = [
      pkgs.playerctl
      pkgs.xdg-terminal-exec # Terminal=true desktop entries use the configured terminal
    ];

    # Plasma's kde-gtk-config left a plain ~/.gtkrc-2.0 where stylix's symlink
    # goes, which blocks home-manager activation unless it may be replaced.
    gtk.gtk2.force = true;

    systemd.user.services.swaybg = lib.mkIf (wallpapers != { }) {
      Unit = {
        Description = "Wallpaper";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${lib.getExe pkgs.swaybg} ${
          lib.concatStringsSep " " (
            lib.mapAttrsToList (output: image: "-o ${output} -i ${image} -m fill") wallpapers
          )
        }";
        Restart = "on-failure";
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };

    wayland.windowManager.niri = {
      enable = true;
      package = inputs.biri.packages.${pkgs.stdenv.hostPlatform.system}.niri;
      # The NixOS module owns the session units and portals.
      systemd.enable = false;
      portalPackage = null;

      # mkDefault marks what hosts override.
      settings = {
        prefer-no-csd = { };
        hotkey-overlay.skip-at-startup = { };

        screenshot-path = "~/Pictures/Screenshots/Screenshot-%Y-%m-%d-%H-%M-%S.png";

        cursor = {
          xcursor-theme = config.stylix.cursor.name;
          xcursor-size = config.stylix.cursor.size;
        };

        input = {
          keyboard.xkb.layout = "us";
          touchpad = {
            tap = { };
            natural-scroll = { };
          };
          focus-follows-mouse._props.max-scroll-amount = "0%";
          # Not on e-ink, where dragging the cursor across the panel ghosts.
          warp-mouse-to-focus = lib.mkIf features.animations { };
        };

        # Lets a notification's action raise its window.
        debug.honor-xdg-activation-with-invalid-serial = { };

        _children = [
          # Square corners: clipping trims apps that draw their own rounded CSD.
          { window-rule.clip-to-geometry = true; }
          {
            window-rule = {
              match._props.app-id = "^dev[.]noctalia[.]Noctalia$";
              open-floating = true;
            };
          }
          # Noctalia asks for blur by itself; Dither Press has none.
          {
            layer-rule = {
              match._props.namespace = "^noctalia-";
              background-effect.blur = false;
            };
          }
        ];

        animations =
          if features.animations then
            {
              window-open = {
                duration-ms = 260;
                curve = "ease-out-cubic";
                custom-shader = shaders.open;
              };
              window-close = {
                duration-ms = 200;
                curve = "ease-out-quad";
                custom-shader = shaders.close;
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
          # Open full width: no half-empty screen with a lone window. Mod+R
          # cycles down to ⅓/½/⅔ when tiling two side by side.
          default-column-width.proportion = 1.0;

          # Focus is carried twice: an ink keyline and the accent plate printed
          # off-register behind it.
          focus-ring.off = { };
          border = {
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
          "Mod+Q" = once { close-window = { }; };

          # Programs and the shell. keyd turns a Super tap into XF86Tools.
          "Mod+Return".spawn = "ghostty";
          "Mod+D" = once (noctalia [
            "panel-toggle"
            "launcher"
          ]);
          "XF86Tools" = lib.mkDefault (
            once (noctalia [
              "panel-toggle"
              "launcher"
            ])
          );
          "Mod+S" = once (noctalia [
            "panel-toggle"
            "control-center"
          ]);
          "Mod+V" = once (noctalia [
            "panel-toggle"
            "clipboard"
          ]);
          "Mod+Alt+L" = once (noctalia [
            "session"
            "lock"
          ]);
          # The journal quick terminal (./journal.nix). A game that inhibits
          # compositor shortcuts must not swallow the key that puts it away.
          "Alt+J" = {
            _props = {
              repeat = false;
              allow-inhibiting = false;
            };
            spawn = config.lib.journal.toggle;
          };
          "Mod+Shift+E".quit = { };
          "Mod+Shift+P".power-off-monitors = { };

          "Print".screenshot = { };
          "Mod+Print".screenshot-screen = { };
          "Mod+Shift+Print".screenshot-window = { };

          "XF86AudioRaiseVolume" = whenLocked (noctalia [ "volume-up" ]);
          "XF86AudioLowerVolume" = whenLocked (noctalia [ "volume-down" ]);
          "XF86AudioMute" = once (whenLocked (noctalia [ "volume-mute" ]));
          "XF86AudioMicMute" = once (whenLocked (noctalia [ "mic-mute" ]));
          "XF86AudioPlay" = once (whenLocked {
            spawn = [
              "playerctl"
              "play-pause"
            ];
          });
          "XF86AudioNext" = whenLocked {
            spawn = [
              "playerctl"
              "next"
            ];
          };
          "XF86AudioPrev" = whenLocked {
            spawn = [
              "playerctl"
              "previous"
            ];
          };
          # scripts/brightness.janet: backlight or DDC, whichever the host has.
          "XF86MonBrightnessUp" = whenLocked {
            spawn = [
              "brightness"
              "up"
            ];
          };
          "XF86MonBrightnessDown" = whenLocked {
            spawn = [
              "brightness"
              "down"
            ];
          };

          # Airplane mode. Not when locked: a lock screen shouldn't expose a radio
          # kill switch that could cut off remote-locate.
          "XF86RFKill" = once airplaneToggle;
          "Mod+Shift+A" = once airplaneToggle;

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
        # Workspaces: Mod+N focuses, Mod+Shift+N moves.
        // lib.mergeAttrsList (
          map (n: {
            "Mod+${toString n}".focus-workspace = n;
            "Mod+Shift+${toString n}".move-column-to-workspace = n;
          }) (lib.range 1 9)
        );
      };
    };
  };
}
