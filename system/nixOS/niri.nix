# biri, a niri fork that keeps niri's commands, units and config path: the
# session every Linux desktop logs into (greetd autologin on desktop
# and eink, SDDM on the pocket). Its config is home/linux/niri.nix; the bar,
# launcher, notifications, lock screen and polkit agent are Noctalia's
# (home/linux/noctalia.nix).
{ inputs, pkgs, ... }:
{
  programs.niri = {
    enable = true;
    package = inputs.biri.packages.${pkgs.stdenv.hostPlatform.system}.niri;
  };

  services = {
    # Battery and peripheral charge for the shell.
    upower.enable = true;

    # Tap Super to emit F13 while preserving Super as the modifier for chords.
    # XKB calls F13 XF86Tools; home/linux/niri.nix binds it.
    keyd = {
      enable = true;
      keyboards.default = {
        ids = [ "*" ];
        settings = {
          global.overload_tap_timeout = 200;
          main.meta = "overload(meta, f13)";
        };
      };
    };
  };
}
