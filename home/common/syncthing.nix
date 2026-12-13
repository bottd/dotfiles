{ host, lib, ... }:
# This workstation's spoke of the chalet mesh in lib/syncthing.nix: it syncs
# with loge only, which is always on.
let
  mesh = import ../../lib/syncthing.nix;
  inherit (mesh) hub;
in
lib.mkIf host.syncthing.enable {
  services.syncthing = {
    enable = true;
    overrideDevices = true;
    overrideFolders = true;
    settings = {
      inherit (mesh) options;
      devices.${hub.name} = { inherit (hub) id addresses; };
      folders.chalet = mesh.folders.chalet // {
        path = "~/chalet";
        devices = [ hub.name ];
      };
    };
  };
}
