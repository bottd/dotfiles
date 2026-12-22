{ lib, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../system/common/linux
    ../../system/nixOS/plasma-lite.nix
  ];

  environment.etc = {
    # Hide the idle cursor: on e-ink it is one more thing to ghost.
    "xdg/kwinrc".text = ''
      [Plugins]
      hidecursorEnabled[$i]=true

      [Effect-hidecursor]
      InactivityDuration[$i]=3
    '';

    # Stay on when idle: a page left open stays readable, and SSH sessions and
    # background jobs keep running. AutoSuspendAction 0 is "do nothing".
    "xdg/powerdevilrc".text =
      lib.concatMapStrings
        (profile: ''
          [${profile}][Display]
          DimDisplayWhenIdle[$i]=false
          TurnOffDisplayWhenIdle[$i]=false

          [${profile}][SuspendAndShutdown]
          AutoSuspendAction[$i]=0

        '')
        [
          "AC"
          "Battery"
          "LowBattery"
        ];

    "xdg/kscreenlockerrc".text = ''
      [Daemon]
      Autolock[$i]=false
    '';
  };
}
