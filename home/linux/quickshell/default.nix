{
  config,
  lib,
  pkgs,
  features,
  ...
}:
# The Quickshell bar, key overlay and level popups. Only the pocket runs it
# (hosts/pocket/home.nix imports it); the other hosts use Noctalia's
# bar (../noctalia.nix).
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

  printShader =
    (import ../shaders.nix {
      inherit lib;
      inherit (press.colors) plate;
    }).qtPrint;

  # The QML modules plus the compiled print shader, so PrintEffect.qml can
  # resolve it next to itself.
  quickshellModules =
    pkgs.runCommand "quickshell-modules" { nativeBuildInputs = [ pkgs.qt6.qtshadertools ]; }
      ''
        cp -r ${./modules} $out
        chmod -R u+w $out
        qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 \
          -o $out/press-print.frag.qsb ${pkgs.writeText "press-print.frag" printShader}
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
  # `quickshell`) means every launcher finds it: the service
  # below or a shell.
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
  home.packages = [ quickshell ]; # the wrapped one above

  systemd.user.services.quickshell = {
    Unit = {
      Description = "Quickshell bar and key overlay";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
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

  xdg.configFile = {
    "quickshell/shell.qml".source = ./shell.qml;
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
            // Every size in the shell derives from fontSize so the pocket
            // (base 18) scales instead of overflowing a layout tuned for 12.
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
            readonly property var lockCommand: ["loginctl", "lock-session"]
            readonly property var screenshotCommand: ["niri", "msg", "action", "screenshot"]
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
}
