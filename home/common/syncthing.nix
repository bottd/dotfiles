{
  host,
  inventory,
  lib,
  ...
}:
# This host's end of the tailnet Syncthing mesh described in lib/syncthing.nix.
let
  mesh = import ../../lib/syncthing.nix { inherit lib inventory; };
  peers = mesh.peersOf host.hostName;
in
lib.mkIf host.syncthing.enable {
  services.syncthing = {
    enable = true;
    overrideDevices = true;
    overrideFolders = true;
    settings = {
      inherit (mesh) options;
      devices = peers;
      folders.chalet = mesh.folders.chalet // {
        path = "~/chalet";
        devices = builtins.attrNames peers;
      };
    };
  };
}
