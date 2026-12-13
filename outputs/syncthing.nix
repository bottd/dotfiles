# The chalet Syncthing mesh (lib/syncthing.nix), for loge to serve as its hub
# with the same folder settings as the workstations.
{
  flake.syncthing = import ../lib/syncthing.nix;
}
