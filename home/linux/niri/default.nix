{
  config,
  lib,
  pkgs,
  hostName,
  features,
  ...
}:
let
  press = config.lib.ditherPress;

  # rfkill soft-blocks every radio via /dev/rfkill's uaccess ACL — no root needed.
  # `-o SOFT` drops the hardware-block column, which reads "unblocked" even while a
  # radio is soft-blocked and would otherwise pin this to the block branch forever.
  airplaneToggle = ''
    if LC_ALL=C rfkill -n -o SOFT | grep -q unblocked; then
      rfkill block all
    else
      rfkill unblock all
    fi
  '';

  qmltermwidget = pkgs.callPackage ./qmltermwidget.nix {
    inherit (config.lib.stylix) colors;
  };

  shaders = import ./shaders.nix {
    inherit lib;
    inherit (press.colors) plate;
  };

  # The QML modules plus the compiled print shader, so PrintEffect.qml can
  # resolve it next to itself.
  quickshellModules =
    pkgs.runCommand "quickshell-modules" { nativeBuildInputs = [ pkgs.qt6.qtshadertools ]; }
      ''
        cp -r ${./quickshell/modules} $out
        chmod -R u+w $out
        qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 \
          -o $out/press-print.frag.qsb ${pkgs.writeText "press-print.frag" shaders.qtPrint}
        # Top-level labels of the public suffix list, so the web panel can tell
        # git.drake.bot (a URL) from flake.nix (a search) the way Glide does.
        {
          echo '.pragma library'
          printf 'var tlds = new Set(['
          awk '!/^\/\// && NF { n = split($1, p, "."); print tolower(p[n]) }' \
            ${pkgs.publicsuffix-list}/share/publicsuffix/public_suffix_list.dat \
            | sort -u | sed 's/.*/"&"/' | paste -sd,
          echo ']);'
        } > $out/tlds.js
      '';

  # KeyOverlay.qml imports QMLTermWidget, and without it on the import path
  # the whole config fails to load. Wrapping the package (both `qs` and
  # `quickshell`) means every launcher finds it: the systemd unit, the
  # pocket's Plasma autostart, or a shell.
  quickshell = pkgs.symlinkJoin {
    name = "quickshell-with-qmltermwidget";
    paths = [ pkgs.quickshell ];
    # Binary, not bash: every `qs ipc call` keybind goes through it.
    nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
    postBuild = ''
      for bin in qs quickshell; do
        wrapProgram $out/bin/$bin \
          --prefix QML_IMPORT_PATH : ${qmltermwidget}/${pkgs.qt6.qtbase.qtQmlPrefix}
      done
    '';
    meta.mainProgram = "quickshell";
  };

  # Media keys change the level, then ask the shell to show it.
  showLevel = kind: "qs ipc call levels ${kind}";

  scopeRun =
    args:
    [
      "${pkgs.systemd}/bin/systemd-run"
      "--user"
      "--scope"
      "--quiet"
      "--collect"
    ]
    ++ args;

  searchEngine =
    let
      engines = config.programs.glide-browser.policies.SearchEngines;
    in
    lib.findFirst (
      engine: engine.Name == engines.Default
    ) (throw "glide: default search engine ${engines.Default} is not in SearchEngines.Add") engines.Add;

  # The journal session (../journal.nix), in the terminal QMLTermWidget emulates.
  journalNvim = pkgs.writeShellScript "quickshell-journal" ''
    export COLORTERM=truecolor
    export TERM=xterm-256color
    # Keep a shell parent: QMLTermWidget does not emit finished on CrashExit.
    ${config.lib.journal.nvim}
    exit 0
  '';

in
{
  imports = [ ./host/${hostName}.nix ];

  # `programs.niri` here comes from niri-flake's NixOS module, which injects its
  # home-manager module automatically (via home-manager.sharedModules) — so we
  # must NOT import homeModules.niri again. The same auto-wiring pulls in
  # niri-flake's stylix target (homeModules.stylix, active because stylix is a
  # NixOS module here); it sets the window border + cursor colors with mkDefault;
  # only the border is overridden below (layout.border).

  programs.swaylock.enable = true;

  home.packages =
    with pkgs;
    [
      playerctl
      quickshell # the wrapped one above: let bindings shadow `with pkgs`
      xdg-terminal-exec # Terminal=true desktop entries use the configured terminal
    ]
    ++ lib.optionals features.desktopApps [
      pavucontrol
      networkmanagerapplet # nm-applet's secret agent, nm-connection-editor for the network panel
      xwayland-satellite # X11 apps; niri finds it on PATH and spawns it on demand
    ];

  xdg.configFile = {
    "quickshell/shell.qml".source = ./quickshell/shell.qml;
    "quickshell/modules".source = quickshellModules;
    "quickshell/Theme.qml" = {
      text = ''
        import QtQuick

        QtObject {
            // Colours and the shared sizes come from config.lib.ditherPress
            // (home/common/dither-press.nix), which Glide's chrome and new tab
            // page read too.
            readonly property color background: "${press.colors.paper}"
            readonly property color surfaceHover: "${press.colors.hover}"
            readonly property color textMuted: "${press.colors.muted}"
            // Dither Press: ink keylines, one accent plate printed off-register
            // behind whatever is selected, square trims everywhere.
            readonly property color ink: "${press.colors.ink}"
            readonly property color plate: "${press.colors.plate}"
            readonly property int radius: 0
            readonly property int plateOffset: ${toString press.sizes.plateOffset}
            readonly property int ruleWidth: ${toString press.sizes.rule}
            readonly property int pressOffset: ${toString press.sizes.pressOffset}
            readonly property int panelOffset: ${toString press.sizes.panelOffset}
            readonly property int headingSize: ${toString press.sizes.heading}
            readonly property int captionSize: ${toString press.sizes.caption}
            readonly property int gap: ${toString press.sizes.gap}
            readonly property int inset: ${toString press.sizes.inset}
            // Halftone band above the bar where its paper breaks up into the
            // wallpaper. Its height is included in the bar's exclusive zone.
            readonly property int seamHeight: ${toString press.sizes.seam}
            readonly property int seamCell: ${toString press.sizes.seamCell}
            readonly property color statusPositive: "${press.colors.positive}"
            readonly property color statusWarning: "${press.colors.warning}"
            readonly property color danger: "${press.colors.danger}"
            readonly property string fontFamily: ${builtins.toJSON press.font}
            readonly property int fontSize: ${toString press.sizes.font}
            // Every size in the shell derives from fontSize so the eink host
            // (base 20) scales instead of overflowing a layout tuned for 12.
            // The comments give the resolved value at fontSize 12.
            readonly property int controlSize: Math.round(fontSize * 2.35)   // 28
            readonly property int barHeight: Math.round(fontSize * 2.7)      // 32
            readonly property int rowHeight: Math.round(fontSize * 2.5)      // 30
            readonly property int listRowHeight: Math.round(fontSize * 4)    // 48
            readonly property int iconSize: Math.round(fontSize * 1.5)       // 18
            readonly property int listIconSize: Math.round(fontSize * 1.85)  // 22
            // The square, circle or diamond that travels with a status hue.
            readonly property int markerSize: Math.max(5, Math.round(fontSize / 2.4)) // 5
            readonly property int overlayGap: Math.round(fontSize * 1.33)    // 16
            readonly property int overlayEdgeMargin: Math.round(fontSize * 10) // 120
            readonly property bool animationsEnabled: ${lib.boolToString features.animations}
            readonly property string journalProgram: ${builtins.toJSON journalNvim}
            readonly property var airplaneToggleCommand: ${
              builtins.toJSON [
                "sh"
                "-c"
                airplaneToggle
              ]
            }
            // Lock and screenshot belong to the compositor: swaylock and niri's
            // own screenshot UI, or Plasma's under Kiri (the pocket).
            readonly property var lockCommand: ${
              builtins.toJSON (
                if features.desktopEnvironment == "plasma" then
                  [
                    "loginctl"
                    "lock-session"
                  ]
                else
                  [
                    "systemd-run"
                    "--user"
                    "--collect"
                    "--"
                    "swaylock"
                  ]
              )
            }
            readonly property var screenshotCommand: ${
              builtins.toJSON (
                if features.desktopEnvironment == "plasma" then
                  [
                    "spectacle"
                    "--region"
                    "--background"
                    "--copy-image"
                  ]
                else
                  [
                    "niri"
                    "msg"
                    "action"
                    "screenshot"
                  ]
              )
            }
            // The toggle's own test, for the overlay row that says which way it will go.
            readonly property var airplaneStateCommand: ["rfkill", "-n", "-o", "SOFT"]
            readonly property var launcherCommand: ${
              builtins.toJSON (scopeRun [
                "--"
                "${pkgs.gtk3}/bin/gtk-launch"
              ])
            }
            readonly property var browserCommand: ${
              builtins.toJSON (scopeRun [
                # Otherwise the scope is named after the command line and the
                # URL or search lands in the journal.
                "--description=Glide"
                "--"
                (lib.getExe' config.programs.glide-browser.finalPackage "glide")
                # glide.desktop passes this too; without it a cold start sets
                # app_id glide-glide.
                "--name"
                "glide"
                "--new-window"
              ])
            }
            // Aurelia (the headless Steam client behind the Games list) was
            // removed; an empty list command hides the panel's Games entry.
            readonly property var gamesListCommand: []
            readonly property var gameCommand: []
            // Empty without desktop apps, which hides the network panel's editor row.
            readonly property var networkEditorCommand: ${
              builtins.toJSON (
                lib.optionals features.desktopApps (scopeRun [
                  "--description=Connection editor"
                  "--"
                  (lib.getExe' pkgs.networkmanagerapplet "nm-connection-editor")
                ])
              )
            }
            // Glide's default engine, so the web panel and the URL bar agree.
            readonly property string searchName: ${builtins.toJSON searchEngine.Name}
            readonly property string searchUrl: ${builtins.toJSON searchEngine.URLTemplate}
            readonly property string suggestUrl: ${builtins.toJSON searchEngine.SuggestURLTemplate}
        }
      '';
    };
  };

  systemd.user.services.quickshell = {
    Unit = {
      Description = "Quickshell desktop panel";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      # Plasma starts graphical-session.target too; it brings its own panel.
      ConditionEnvironment = "!XDG_CURRENT_DESKTOP=KDE";
      # Quickshell's hot reload keeps the modules directory's cached type list,
      # so a switch that adds a component fails with "X is not a type". A
      # changed module set restarts the service instead.
      X-Restart-Triggers = [ "${quickshellModules}" ];
    };
    Service = {
      ExecStart = lib.getExe quickshell;
      Restart = "on-failure";
      RestartSec = 2;
      TimeoutStopSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  programs = {
    # ---- niri compositor config (typed settings DSL) ------------------
    # niri-flake validates this at build time and generates the KDL. We use
    # `settings` (not raw `config`) because niri-flake's stylix target only
    # writes into `settings` — setting `config` would override it wholesale.
    # niri reloads on rebuild-switch; no restart needed.
    # Dither Press: the desktop is a print shop. Ink (base07) on paper
    # (base00), one spot plate (base09). Depth is plate misregistration — hard
    # offset shadows, never blur — and the one moving moment is windows
    # printing in and lifting out through the wallpaper's ordered dither.
    niri.settings = {
      animations = {
        enable = features.animations;
        window-open = {
          kind.easing = {
            duration-ms = 260;
            curve = "ease-out-cubic";
          };
          custom-shader = shaders.open;
        };
        window-close = {
          kind.easing = {
            duration-ms = 200;
            curve = "ease-out-quad";
          };
          custom-shader = shaders.close;
        };
      };
      input = {
        keyboard.xkb.layout = "us";
        touchpad = {
          tap = true;
          natural-scroll = true;
        };
        focus-follows-mouse = {
          enable = true;
          max-scroll-amount = "0%";
        };
        warp-mouse-to-focus.enable = lib.mkDefault true;
      };

      layout = {
        # mkDefault on the settings hosts actually override (see host/eink.nix),
        # so they can just assign instead of reaching for mkForce.
        # 16 leaves room for the 8px plate offset without it touching the
        # neighbouring column or the bar's halftone seam.
        gaps = lib.mkDefault 16;
        center-focused-column = "never";
        preset-column-widths = [
          { proportion = 0.33333; }
          { proportion = 0.5; }
          { proportion = 0.66667; }
          { proportion = 1.0; }
        ];
        # Open full width — no half-empty screen with a lone window. Mod+R
        # cycles down to ⅓/½/⅔ when tiling two side by side.
        default-column-width.proportion = 1.0;
        # focus-ring / border colors come from stylix (niri-flake stylix target)
        # with mkDefault — plain assignments win. Focus is carried twice: an ink
        # keyline and the accent plate printed off-register behind it.
        border = {
          # 4, not 2: a 2px keyline disappeared against the dithered
          # wallpaper on the 1440p panels.
          width = 4;
          active.color = press.colors.ink;
          inactive.color = lib.mkDefault press.colors.hover;
          urgent.color = press.colors.danger;
        };
        shadow = {
          enable = lib.mkDefault true;
          offset = {
            x = 8;
            y = 8;
          };
          softness = 0;
          spread = 0;
          color = press.colors.plate;
          inactive-color = "${press.colors.rule}55";
        };
        insert-hint.display.color = "${press.colors.plate}80";
        tab-indicator = {
          width = 4;
          gap = 4;
          corner-radius = 0;
          active.color = press.colors.plate;
          inactive.color = press.colors.rule;
          urgent.color = press.colors.danger;
        };
        # Empty-workspace + overview backdrop have no stylix target, so with
        # image = null they'd fall back to niri's gray — wire them by hand.
        background-color = lib.mkDefault press.colors.paper;
      };

      # Overview stacks workspaces like proofs on the drying rack.
      overview = {
        backdrop-color = press.colors.surface;
        workspace-shadow = {
          offset = {
            x = 10;
            y = 10;
          };
          softness = 0;
          spread = 0;
          color = "${press.colors.ink}30";
        };
      };

      # niri-layout (scripts/) rebalances landscape workspaces to even column
      # widths and turns portrait outputs into one vertical scrolling column.
      # Reduced desktops (e-ink) do not need these background helpers.
      spawn-at-startup = lib.optionals features.desktopApps [
        { argv = [ "niri-layout" ]; }
        {
          argv = [
            "nm-applet"
            "--indicator"
          ];
        }
      ];

      prefer-no-csd = true;
      screenshot-path = "~/Pictures/Screenshots/Screenshot-%Y-%m-%d-%H-%M-%S.png";
      hotkey-overlay.skip-at-startup = true;

      # Square corners: a print has a trimmed edge, not a rounded one. Clipping
      # stays on so apps that draw their own rounded CSD get trimmed square.
      window-rules = [
        { clip-to-geometry = true; }
      ];

      binds =
        with config.lib.niri.actions;
        {
          "Mod+Shift+Slash".action = show-hotkey-overlay;

          "Mod+Return".action = spawn "ghostty";
          "Mod+D".action = spawn "qs" "ipc" "call" "launcher" "toggle";
          # eink keeps Mod+B for foliate.
          "Mod+B".action = lib.mkDefault (spawn "qs" "ipc" "call" "web" "toggle");
          "Mod+Space".action = spawn "qs" "ipc" "call" "key-overlay" "toggle";
          # keyd calls this f13; the evdev/XKB mapping exposes it as XF86Tools.
          "XF86Tools" = {
            repeat = false;
            action = spawn "qs" "ipc" "call" "key-overlay" "toggle";
          };
          # The journal quick terminal (../journal.nix). A game that inhibits
          # compositor shortcuts must not swallow the key that puts it away.
          "Mod+J" = {
            repeat = false;
            allow-inhibiting = false;
            action.spawn = config.lib.journal.toggle;
          };
          "Mod+Q".action = close-window;
          "Mod+Alt+L".action = spawn "swaylock";

          # Focus (vim keys)
          "Mod+H".action = focus-column-left;
          "Mod+L".action = focus-column-right;
          # Mod+J is the journal, so focus-down is on bare Alt+J (nothing in a
          # terminal uses it); Alt+K goes the other way from the same chord.
          "Alt+J".action = focus-window-down;
          "Alt+K".action = focus-window-up;
          "Mod+K".action = focus-window-up;

          # Move
          "Mod+Shift+H".action = move-column-left;
          "Mod+Shift+L".action = move-column-right;
          "Mod+Shift+J".action = move-window-down;
          "Mod+Shift+K".action = move-window-up;

          # Monitors (desktop is dual-head)
          "Mod+Ctrl+H".action = focus-monitor-left;
          "Mod+Ctrl+L".action = focus-monitor-right;
          "Mod+Shift+Ctrl+H".action = move-window-to-monitor-left;
          "Mod+Shift+Ctrl+L".action = move-window-to-monitor-right;

          "Mod+Home".action = focus-column-first;
          "Mod+End".action = focus-column-last;

          "Mod+U".action = focus-workspace-down;
          "Mod+I".action = focus-workspace-up;

          # Sizing / layout
          "Mod+F".action = maximize-column;
          "Mod+Shift+F".action = fullscreen-window;
          "Mod+C".action = center-column;
          "Mod+R".action = switch-preset-column-width;
          "Mod+Minus".action = set-column-width "-10%";
          "Mod+Equal".action = set-column-width "+10%";
          "Mod+Comma".action = consume-window-into-column;
          "Mod+Period".action = expel-window-from-column;
          # Mod+Space opens the native Quickshell command overlay, so floating-focus lives on Mod+Tab.
          "Mod+Tab".action = switch-focus-between-floating-and-tiling;
          "Mod+Shift+Space".action = toggle-window-floating;

          # Screenshots (niri built-in). Not bare builders in config.lib.niri.actions;
          # use the path form (empty attrset = default props).
          "Print".action.screenshot = { };
          "Mod+Print".action.screenshot-screen = { };
          "Mod+Shift+Print".action.screenshot-window = { };

          # Media / volume / brightness
          "XF86AudioRaiseVolume" = {
            allow-when-locked = true;
            action = spawn "sh" "-c" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05+; ${showLevel "volume"}";
          };
          "XF86AudioLowerVolume" = {
            allow-when-locked = true;
            action = spawn "sh" "-c" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05-; ${showLevel "volume"}";
          };
          "XF86AudioMute" = {
            allow-when-locked = true;
            action = spawn "sh" "-c" "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle; ${showLevel "volume"}";
          };
          "XF86AudioMicMute" = {
            allow-when-locked = true;
            action = spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle";
          };
          "XF86MonBrightnessUp" = {
            allow-when-locked = true;
            action = spawn "sh" "-c" "brightness up; ${showLevel "brightness"}";
          };
          "XF86MonBrightnessDown" = {
            allow-when-locked = true;
            action = spawn "sh" "-c" "brightness down; ${showLevel "brightness"}";
          };
          "XF86AudioPlay" = {
            allow-when-locked = true;
            action = spawn "playerctl" "play-pause";
          };
          "XF86AudioNext" = {
            allow-when-locked = true;
            action = spawn "playerctl" "next";
          };
          "XF86AudioPrev" = {
            allow-when-locked = true;
            action = spawn "playerctl" "previous";
          };

          # Airplane mode. Not allow-when-locked: a lock screen shouldn't expose a
          # radio kill switch that could cut off remote-locate before a thief does.
          "XF86RFKill".action = spawn "sh" "-c" airplaneToggle;
          "Mod+Shift+A".action = spawn "sh" "-c" airplaneToggle;

          "Mod+Shift+E".action = quit;
          "Mod+Shift+P".action = power-off-monitors;
        }
        # Workspaces: Mod+N focuses, Mod+Shift+N moves. move-column-to-workspace
        # isn't in config.lib.niri.actions as a bare builder (only the -down/-up
        # variants are), so use the path form.
        // builtins.listToAttrs (
          lib.concatMap (i: [
            {
              name = "Mod+${toString i}";
              value.action = focus-workspace i;
            }
            {
              name = "Mod+Shift+${toString i}";
              value.action.move-column-to-workspace = i;
            }
          ]) (lib.range 1 9)
        );
    };

  };

  services.mako = {
    enable = features.desktopApps;
    # Stylix colors the notification; these set it as a trimmed print card
    # with an ink keyline, matching the bar's popups.
    settings = {
      border-radius = 0;
      border-size = 2;
      border-color = lib.mkForce press.colors.ink;
      "urgency=low".border-color = lib.mkForce press.colors.ink;
      "urgency=normal".border-color = lib.mkForce press.colors.ink;
      "urgency=critical".border-color = lib.mkForce press.colors.danger;
      padding = "10,14";
      margin = "12";
    };
  };
  # NetworkManager and Blueman provide tray applets; Quickshell renders their
  # menus in the panel and keeps the click interaction in the tray.
  # The polkit agent comes from niri-flake (niri-flake-polkit / polkit-kde).
}
