{
  config,
  lib,
  pkgs,
  ...
}:
# The pocket keeps its own Quickshell bar and key overlay; Noctalia runs
# without a bar for notifications, level popups, the lock screen, idle and
# polkit.
let
  batteryIdle = lib.getExe (import ../../scripts { inherit pkgs; }).battery-idle;
  overlay = target: {
    spawn = [
      "qs"
      "ipc"
      "call"
      target
      "toggle"
    ];
  };
in
{
  imports = [ ../../home/linux/quickshell ];

  wayland.windowManager.niri.settings = {
    # 1.5: at ~343 dpi the automatic 2.0 is too big. The panel's native 60 Hz
    # mode avoids driving it at 144 Hz on battery. nixos-hardware's kernel
    # `video=` already rotates it.
    output = {
      _args = [ "eDP-1" ];
      mode = "1600x2560@60.000";
      scale = 1.5;
    };

    # An 8" screen shows one window at a time: columns open full width and run
    # to the trim, with no keyline or plate offset around them.
    layout = {
      gaps = 0;
      # Whole blocks: the shared ones carry `on`.
      border = lib.mkForce { off = { }; };
      shadow = lib.mkForce { off = { }; };
      tab-indicator.hide-when-single-tab = { };
    };
    # logind handles it (./default.nix); niri would only suspend.
    input.disable-power-key-handling = { };

    # The top-left corner is where a thumb rests; it kept opening the overview.
    gestures.hot-corners.off = { };

    spawn-at-startup = "ghostty";

    binds = {
      "XF86Tools" = overlay "key-overlay" // {
        _props.repeat = false;
      };
      "Mod+Space" = overlay "key-overlay";
      "Mod+B" = overlay "web";
    };
  };

  programs.noctalia.settings = {
    bar.main.enabled = false;

    # A long sleep hibernates after HibernateDelaySec (./optimizations.nix).
    shell.session.power.suspend = "systemctl suspend-then-hibernate";

    # The lit panel is the biggest battery draw (~7 W idle vs ~4.3 W off): on
    # battery, dim after a minute, off after two, asleep after ten.
    # scripts/battery-idle.janet does the timing.
    idle = {
      # Its fade to black would run even on AC, where the service does nothing.
      pre_action_fade_seconds = 0;
      behavior.battery = {
        action = "command";
        timeout = 60;
        command = "systemctl --user start battery-idle.service";
        resume_command = "systemctl --user stop battery-idle.service";
      };
    };
  };

  systemd.user.services.battery-idle = {
    Unit = {
      Description = "Dim, blank and sleep while idle on battery";
      # Only Noctalia knows when input resumes.
      PartOf = [ "noctalia.service" ];
    };
    Service = {
      ExecStart = batteryIdle;
      ExecStopPost = "${batteryIdle} restore";
      Environment = "PATH=${
        lib.makeBinPath [
          config.programs.noctalia.package
          pkgs.brightnessctl
          pkgs.systemd
        ]
      }";
    };
  };
}
