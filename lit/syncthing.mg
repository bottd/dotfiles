``attr:
title "Syncthing"
kind "tool"
layer "lib"
layer "home/common"
layer "outputs"
``

# Syncthing

Syncthing keeps ``~/chalet`` the same on every workstation. The machines don't
talk to each other. Each one syncs with ``loge``, a server that is always on, and
only over the tailnet. [Tailscale](tailscale.mg) opens the port on that
interface and nowhere else.

## The mesh

Everything the hub and the workstations have to agree on is in one file.

``nix:file="lib/syncthing.nix":
# Chalet syncs hub-and-spoke through loge over the tailnet: each workstation
# (`syncthing.enable` in hosts/default.nix) knows only loge, and loge accepts
# any device that connects from the tailnet (loge's services/syncthing.nix).
# The tailnet is the trust boundary, so loge's is the one device ID written
# down. It is a public key, so a clone of this repo gains nothing from it.
#
# Tailnet only: no global discovery, relays or NAT traversal, and loge is
# dialed at its MagicDNS name, which resolves nowhere else.
let
  port = toString 22000;
in
{
  inherit port;

  hub = {
    name = "loge";
    id = "KTT7GRO-Q6VVTC6-FQNDGVW-C2HO2HK-ZARB7I6-LPCEHFH-ZPOHH3D-7Z2COQR";
    addresses = [
      "tcp://loge:${port}"
      "quic://loge:${port}"
    ];
  };

  options = {
    globalAnnounceEnabled = false;
    localAnnounceEnabled = false;
    relaysEnabled = false;
    natEnabled = false;
    urAccepted = -1;
    listenAddresses = [
      "tcp://0.0.0.0:${port}"
      "quic://0.0.0.0:${port}"
    ];
  };

  # Folder settings minus `path` and `devices`, which each machine adds.
  folders.chalet = {
    versioning = {
      type = "staggered";
      params.maxAge = toString (30 * 24 * 60 * 60);
    };
    # .stignore is per machine, so it lives here. Mirrors chalet's
    # .gitignore; .git stays local (each machine keeps its own history).
    # (?d) lets Syncthing delete these when removing their parent dir.
    ignorePatterns = [
      ".git"
      "(?d).direnv"
      "(?d)result"
      "(?d).cache"
      "(?d).lsp"
      "(?d).clj-kondo"
      "(?d).wrangler"
      "(?d).DS_Store"
      "(?d)Icon?"
    ];
  };
}
``

## A workstation

A host takes part when its inventory entry sets ``syncthing.enable``. It knows
one device, the hub, and adds the two things the shared folder definition leaves
out: where the folder lives here, and who to share it with.

``nix:file="home/common/syncthing.nix":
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
``

## The hub

``loge`` is configured in another repository. The mesh is exported as a flake
output so that it reads the same definition instead of keeping a copy.

``nix:file="outputs/syncthing.nix":
# The chalet Syncthing mesh (lib/syncthing.nix), for loge to serve as its hub
# with the same folder settings as the workstations.
{
  flake.syncthing = import ../lib/syncthing.nix;
}
``
