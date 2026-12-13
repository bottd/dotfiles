{ lib }:
definitions:
let
  inherit (lib) mkOption types;
  appearance = types.enum [
    "light"
    "dark"
  ];
  release = types.strMatching "[0-9]{2}\\.[0-9]{2}";
  evaluated = lib.evalModules {
    modules = [
      {
        options.hosts = mkOption {
          type = types.attrsOf (
            types.submodule (
              { name, config, ... }: {
                options = {
                  hostName = mkOption {
                    type = types.str;
                    readOnly = true;
                    default = name;
                  };
                  system = mkOption {
                    type = types.enum [
                      "x86_64-linux"
                      "aarch64-linux"
                      "aarch64-darwin"
                    ];
                  };
                  format = mkOption {
                    type = types.enum [
                      "nixos"
                      "darwin"
                      "home-manager"
                    ];
                  };
                  username = mkOption { type = types.nonEmptyStr; };
                  autologin = mkOption {
                    type = types.bool;
                    default = false;
                  };
                  appearances = mkOption {
                    type = types.listOf appearance;
                    default = [
                      "light"
                      "dark"
                    ];
                  };
                  stateVersion = {
                    system = mkOption {
                      type = types.nullOr (types.either release types.ints.positive);
                      default = null;
                    };
                    home = mkOption { type = release; };
                  };
                  theme = {
                    appearance = mkOption {
                      type = appearance;
                      default = "light";
                    };
                    scheme = mkOption {
                      type = types.nonEmptyStr;
                      default = "melange";
                    };
                    baseFontSize = mkOption {
                      type = types.ints.positive;
                      default = 12;
                    };
                  };
                  features = {
                    desktopEnvironment = mkOption {
                      type = types.nullOr (
                        types.enum [
                          "niri"
                          "mango"
                          "plasma"
                          "macos"
                        ]
                      );
                      default = null;
                    };
                    desktopApps = mkOption {
                      type = types.bool;
                      default = config.features.desktopEnvironment != null;
                    };
                    animations = mkOption {
                      type = types.bool;
                      default = config.features.desktopApps;
                    };
                    gaming = mkOption {
                      type = types.bool;
                      default = false;
                    };
                  };
                  # Syncthing peer over the tailnet (home/common/syncthing.nix).
                  # Device IDs are public keys, so they are safe in a public
                  # repo; addresses are MagicDNS names that resolve only on the
                  # tailnet.
                  syncthing = {
                    enable = mkOption {
                      type = types.bool;
                      default = false;
                    };
                    tailnetName = mkOption {
                      type = types.nonEmptyStr;
                      default = name;
                    };
                    # null until the host has run Syncthing once; peers skip it.
                    id = mkOption {
                      type = types.nullOr (types.strMatching "[A-Z0-9]{7}(-[A-Z0-9]{7}){7}");
                      default = null;
                    };
                  };
                  nix = {
                    maxJobs = mkOption {
                      type = types.either types.ints.unsigned (types.enum [ "auto" ]);
                      default = "auto";
                    };
                    cores = mkOption {
                      type = types.ints.unsigned;
                      default = 0;
                    };
                  };
                };
              }
            )
          );
        };
      }
      { hosts = definitions; }
    ];
  };
  validate =
    name: host:
    let
      require = condition: message: lib.throwIfNot condition "Host ${name}: ${message}";
      homeOnly = host.format == "home-manager";
      darwin = lib.hasSuffix "-darwin" host.system;
      desktop = host.features.desktopEnvironment;
    in
    require (homeOnly || (host.format == "darwin") == darwin) "format and platform disagree" (
      require
        (
          if homeOnly then
            host.stateVersion.system == null
          else if darwin then
            builtins.isInt host.stateVersion.system
          else
            builtins.isString host.stateVersion.system
        )
        "invalid system state version for format"
        (
          require (desktop == null || (if darwin then desktop == "macos" else desktop != "macos"))
            "desktop environment does not match platform"
            (
              require
                (
                  desktop != null
                  || !(
                    host.features.desktopApps || host.features.animations || host.features.gaming || host.autologin
                  )
                )
                "desktop capabilities require a desktop environment"
                (
                  require (host.appearances == [ ] || builtins.elem host.theme.appearance host.appearances)
                    "default appearance must be supported"
                    (require (lib.unique host.appearances == host.appearances) "appearances must be unique" host)
                )
            )
        )
    );
in
lib.mapAttrs validate evaluated.config.hosts
