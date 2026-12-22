{
  pkgs,
  username,
  ...
}:
# The autologin path (desktop, eink). Non-autologin hosts get sddm.nix instead.
{
  services.greetd.enable = true;

  services.greetd.settings.default_session = {
    # From system/nixOS/plasma.nix.
    command = "${pkgs.kdePackages.plasma-workspace}/bin/startplasma-wayland";
    user = username;
  };
}
