# One Syncthing mesh over the tailnet, shared by home/common/syncthing.nix and
# by loge (via this flake's `syncthing` output), so every device ID is written
# once.
#
# Tailnet only: no global discovery, relays or NAT traversal, and each peer is
# dialed at its MagicDNS name, which resolves nowhere else. Device IDs are
# public keys, so a clone of this repo cannot join without one of our private
# keys (which never leave each machine).
{ lib, inventory }:
let
  port = toString 22000;

  # Peers whose config lives outside this flake. loge is always on, so the
  # workstations sync through it without ever being online together.
  external = {
    loge = {
      tailnetName = "loge";
      id = "KTT7GRO-Q6VVTC6-FQNDGVW-C2HO2HK-ZARB7I6-LPCEHFH-ZPOHH3D-7Z2COQR";
    };
  };

  members =
    lib.mapAttrs (_: host: { inherit (host.syncthing) tailnetName id; }) (
      lib.filterAttrs (_: host: host.syncthing.enable) inventory
    )
    // external;
in
{
  inherit port;

  # Every member except `self` whose ID is known, as Syncthing devices.
  peersOf =
    self:
    lib.mapAttrs (_: member: {
      inherit (member) id;
      addresses = [
        "tcp://${member.tailnetName}:${port}"
        "quic://${member.tailnetName}:${port}"
      ];
    }) (lib.filterAttrs (name: member: name != self && member.id != null) members);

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
