{ pkgs, ... }:
# Plasma lite: Plasma without its default apps, indexer and login extras, for the smaller
# hosts (pocket, eink).
{
  environment = {
    plasma6.excludePackages = with pkgs.kdePackages; [
      baloo-widgets
      discover
      dolphin-plugins
      elisa
      kate
      khelpcenter
      konsole
      krdp
      okular
      plasma-browser-integration
      plasma-workspace-wallpapers
    ];

    # [$i] locks a key, so nothing already in ~/.config can override it.
    etc = {
      # No splash screen.
      "xdg/ksplashrc".text = ''
        [KSplash]
        Engine[$i]=none
        Theme[$i]=None
      '';

      # Start clean, so a restored session doesn't double up Ghostty; log out
      # without the confirmation screen.
      "xdg/ksmserverrc".text = ''
        [General]
        loginMode[$i]=emptySession
        confirmLogout[$i]=false
      '';

      # No file indexing.
      "xdg/baloofilerc".text = ''
        [Basic Settings]
        Indexing-Enabled[$i]=false
      '';
    };
  };

  programs.kde-pim.enable = false;
}
