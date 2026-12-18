``attr:
title "Deadlock"
kind "tool"
layer "home/linux"
``

# Deadlock

Launch options and a few console variables for Deadlock, declared through
[Steam](steam.mg)'s per-app configuration.

``nix:file="home/linux/games/deadlock.nix":
_: {
  programs.steam.config.apps."1422450" = {
    name = "Deadlock";
    compatTool = "GE-Proton";
    env.LD_PRELOAD = "";
    wrappers = [ "gamemoderun" ];
    args = [ "-no_prewarm_map" ];

    # The game rewrites video.txt and its keybind files on exit, so only settings
    # that can be reapplied as console variables at launch are declared here.
    # Paths are relative to the install directory (steamapps/common/Deadlock).
    files.game.patch."game/citadel/cfg/autoexec.cfg" = {
      format = "sourceConvars";
      createIfMissing = true;
      content = {
        # Motion blur has no menu toggle.
        r_citadel_motion_blur = 0;
        r_depth_of_field = 0;
        sensitivity = 0.347;
      };
    };
  };
}
``
