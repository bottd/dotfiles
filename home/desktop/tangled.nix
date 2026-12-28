{
  features,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  # The `tangled` command-line tool. Desktop hosts only: it compiles from source.
  home.packages = lib.optionals features.desktopApps [
    inputs.tangled.packages.${pkgs.stdenv.hostPlatform.system}.cli
  ];
}
