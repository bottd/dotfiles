# The tailnet Syncthing mesh (lib/syncthing.nix), for loge to join with the
# same device IDs and folder settings as the workstations.
{ inputs, ... }:
let
  inherit (inputs.nixpkgs) lib;
  inherit (import ../lib { inherit inputs; }) inventory;
in
{
  flake.syncthing = import ../lib/syncthing.nix { inherit lib inventory; };
}
