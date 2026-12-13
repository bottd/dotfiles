{
  sh = {
    system = "x86_64-linux";
    format = "home-manager";
    username = "drake";
    appearances = [ ];
    stateVersion.home = "26.05";
  };
  desktop = {
    system = "x86_64-linux";
    format = "nixos";
    username = "drakeb";
    autologin = true;
    features = {
      desktopEnvironment = "plasma";
      gaming = true;
    };
    syncthing = {
      enable = true;
      id = "B62A4OR-PD6TJYE-GAR45AJ-KHWWT3K-JRCBYRU-Z7I3R2H-7SVOEJJ-5FG4PQW";
    };
    stateVersion = {
      system = "25.05";
      home = "26.05";
    };
  };
  eink = {
    system = "x86_64-linux";
    format = "nixos";
    username = "drakeb";
    autologin = true;
    # e-ink, no dark mode
    appearances = [ "light" ];
    features = {
      desktopEnvironment = "niri";
      desktopApps = false;
    };
    theme = {
      baseFontSize = 20;
      scheme = "primer";
    };
    stateVersion = {
      system = "25.05";
      home = "26.05";
    };
  };
  pocket = {
    system = "x86_64-linux";
    format = "nixos";
    username = "drakeb";
    features.desktopEnvironment = "plasma";
    syncthing.enable = true;
    # 8.8" panel held close: the terminal (and the Dither Press sizes derived
    # from it) runs large.
    theme.baseFontSize = 18;
    nix = {
      maxJobs = 2;
      cores = 2;
    };
    stateVersion = {
      system = "25.05";
      home = "26.05";
    };
  };
  macbook = {
    system = "aarch64-darwin";
    format = "darwin";
    username = "drakebott";
    features = {
      desktopEnvironment = "macos";
      gaming = true;
    };
    syncthing = {
      enable = true;
      tailnetName = "macbook-pro";
    };
    stateVersion = {
      system = 6;
      home = "26.05";
    };
  };
}
