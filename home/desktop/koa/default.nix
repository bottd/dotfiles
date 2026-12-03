{ inputs, pkgs, ... }:
{
  # Koa: experimental Janet-scripted modal editor (https://tangled.org/amartin.beer/koa).
  home.packages = [ (pkgs.callPackage ../../../packages/koa { src = inputs.koa; }) ];

  xdg.configFile = {
    "koa/melange.janet".source = ./melange.janet;
    # Includes resolve relative to ~/.config/koa. Light/dark follows the
    # terminal background (OSC 11).
    "koa/init.janet".text = ''
      (koa/config/include "melange.janet")
      (koa/colorscheme/activate :melange)
    '';
  };
}
