{
  pkgs,
  username,
  host,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isLinux;
in
{
  home = {
    inherit username;
    stateVersion = host.stateVersion.home;
    homeDirectory = if isLinux then "/home/${username}" else "/Users/${username}";
  };

  programs.home-manager.enable = true;

  # The system nix.gc runs as root and never sees the XDG user profiles
  # (~/.local/state/nix/profiles: home-manager, `nix profile`), so they pile
  # up. Mirror the system policy in system/common/nix.nix.
  nix.gc = {
    automatic = true;
    dates = [ "weekly" ];
    options = "--delete-older-than 30d";
  };
  fonts.fontconfig.enable = isLinux;
  xdg.enable = true;
}
