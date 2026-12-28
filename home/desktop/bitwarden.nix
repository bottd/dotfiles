{
  config,
  features,
  lib,
  pkgs,
  ...
}:
let
  sshAuthSock = "${config.home.homeDirectory}/.bitwarden-ssh-agent.sock";

  # The Bitwarden key registered on Tangled for drake.dev ("Desktop -
  # tangled.org"). The agent holds several keys; pointing at the public half
  # makes ssh offer only this one, since a knot takes the first key it knows as
  # the account that is connecting.
  tangledKey = pkgs.writeText "tangled.pub" ''
    ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFB07D8iATdVm4uwjbRciXbFVyGdZpOVS1C8/hNcVmxR
  '';
  # The key registered for loam.software ("git.loam.software").
  loamKey = pkgs.writeText "loam.pub" ''
    ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICVm/4AwyGjmzD+rkx1MJDihSCcjNBmlWMn0LdpLjN1J
  '';

  knot = {
    hostname = "knot.drake.bot";
    port = 2223;
    user = "git";
    identitiesOnly = true;
  };
  knotUrl = "ssh://git@knot.drake.bot:2223";
in
{
  home = {
    packages = [
      pkgs.rbw
      pkgs.pinentry-curses
    ]
    ++ lib.optionals features.desktopApps [
      pkgs.bitwarden-desktop
    ];

    sessionVariables = lib.mkIf features.desktopApps {
      SSH_AUTH_SOCK = sshAuthSock;
    };
  };

  programs.ssh = lib.mkIf features.desktopApps {
    enable = true;
    enableDefaultConfig = false;
    matchBlocks = {
      "tangled.org" = {
        identityFile = "${tangledKey}";
        identitiesOnly = true;
      };
      "knot.drake.bot" = knot // {
        identityFile = "${tangledKey}";
      };
      # ssh cannot tell repositories apart, so loam.software's use this alias.
      "knot-loam" = knot // {
        identityFile = "${loamKey}";
        extraOptions.HostKeyAlias = "[knot.drake.bot]:2223";
      };
    };
  };

  # Keeps the ordinary clone URL while connecting with the loam.software key.
  programs.git.settings.url = lib.mkIf features.desktopApps {
    "ssh://knot-loam/loam.software/".insteadOf = "${knotUrl}/loam.software/";
  };

  # sessionVariables only reach shells
  launchd.agents.bitwarden-ssh-auth-sock =
    lib.mkIf (features.desktopApps && pkgs.stdenv.hostPlatform.isDarwin)
      {
        enable = true;
        config = {
          ProgramArguments = [
            "/bin/launchctl"
            "setenv"
            "SSH_AUTH_SOCK"
            sshAuthSock
          ];
          RunAtLoad = true;
        };
      };

  xdg.configFile."rbw/config.json".text = builtins.toJSON {
    email = "me@drake.dev";
    pinentry = lib.getExe pkgs.pinentry-curses;
  };
}
