{ inputs, pkgs, ... }:
{
  # Koa: experimental Janet-scripted modal editor (https://tangled.org/amartin.beer/koa),
  # built from the darwin branch of my fork.
  home.packages = [ inputs.koa.packages.${pkgs.stdenv.hostPlatform.system}.default ];

  xdg.configFile = {
    "koa/melange.janet".source = "${inputs.koa}/themes/melange.janet";
    # Includes resolve relative to ~/.config/koa. Light/dark follows the
    # terminal background (OSC 11).
    "koa/init.janet".text = ''
      (koa/config/include "melange.janet")
      (koa/colorscheme/activate :melange)
    '';
  };
}
