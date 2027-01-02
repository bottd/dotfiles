{ lib, pkgs, ... }:
let
  prismlauncher =
    (pkgs.prismlauncher.override {
      jdks =
        with pkgs;
        [
          temurin-bin-25
          temurin-bin-21
          temurin-bin-17
        ]
        ++ lib.optional stdenv.hostPlatform.isLinux temurin-bin-8;
    }).overrideAttrs
      (
        old:
        lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          dontWrapQtApps = true;
          buildCommand = old.buildCommand + ''
            exe=$out/Applications/PrismLauncher.app/Contents/MacOS/prismlauncher
            target=$(readlink -e "$exe")
            rm "$exe"
            makeQtWrapper "$target" "$exe"
          '';
        }
        # Since 26.3 Minecraft uses SDL3, which falls back to Xwayland because biri
        # has no fifo-v1. The pointer escapes the window there.
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          qtWrapperArgs = old.qtWrapperArgs ++ [ "--set-default SDL_VIDEO_DRIVER wayland" ];
        }
      );
in
{
  home.packages = [ prismlauncher ];

  programs.java = {
    enable = true;
    package = pkgs.temurin-bin-21;
  };
}
