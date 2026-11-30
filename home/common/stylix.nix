{
  lib,
  pkgs,
  features,
  ...
}:
let
  desktop = features.desktopEnvironment != null;
  inherit (pkgs.stdenv.hostPlatform) isLinux;
in
{
  stylix = {
    # stylix only applies the cursor on Linux, but its x11 target still flips
    # home.pointerCursor.x11 on when one is set, leaving darwin with a nameless
    # pointerCursor that fails eval.
    cursor = lib.mkIf (isLinux && desktop) {
      name = lib.mkDefault "Bibata-Modern-Classic";
      package = lib.mkDefault pkgs.bibata-cursors;
      size = lib.mkDefault 24;
    };

    targets.gtk.enable = isLinux && desktop;
  };

  fonts.fontconfig.configFile.monolisa-nerd-font = lib.mkIf (isLinux && desktop) {
    enable = true;
    priority = 60;
    text = ''
      <?xml version="1.0"?>
      <!DOCTYPE fontconfig SYSTEM "fonts.dtd">
      <fontconfig>
        <match target="pattern">
          <test name="family" compare="eq" qual="any">
            <string>MonoLisa Nerd Font</string>
          </test>
          <edit name="family" mode="prepend" binding="strong">
            <string>MonoLisa Variable</string>
            <string>Symbols Nerd Font Mono</string>
          </edit>
        </match>
      </fontconfig>
    '';
  };

}
