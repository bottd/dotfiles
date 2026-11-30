{
  config,
  pkgs,
  username,
  features,
  ...
}:
# The autologin path (desktop, eink). Non-autologin hosts get sddm.nix instead.
{
  services.greetd.enable = true;

  services.greetd.settings.default_session = {
    command =
      if features.desktopEnvironment == "mango" then
        # From system/nixOS/mango.nix.
        "/run/current-system/sw/bin/mango-session"
      else if features.desktopEnvironment == "plasma" then
        # From system/nixOS/plasma.nix.
        "${pkgs.kdePackages.plasma-workspace}/bin/startplasma-wayland"
      else
        "${config.programs.niri.package}/bin/niri-session";
    user = username;
  };
}
