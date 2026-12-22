{
  imports = [
    ./hardware-configuration.nix
    ../../system/common/linux
    ../../system/nixOS/plasma-lite.nix
  ];

  # Hide the idle cursor: on e-ink it is one more thing to ghost.
  environment.etc."xdg/kwinrc".text = ''
    [Plugins]
    hidecursorEnabled[$i]=true

    [Effect-hidecursor]
    InactivityDuration[$i]=3
  '';
}
