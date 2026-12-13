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
