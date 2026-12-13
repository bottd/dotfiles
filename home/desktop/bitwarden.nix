{
  config,
  features,
  lib,
  pkgs,
  ...
}:
let
  sshAuthSock = "${config.home.homeDirectory}/.bitwarden-ssh-agent.sock";

  # The Bitwarden key registered on Tangled ("Desktop - tangled.org"). The
  # agent holds several keys; pointing at the public half makes ssh offer only
  # this one, since the knot rejects pushes signed by any other key.
  tangledKey = pkgs.writeText "tangled.pub" ''
    ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFB07D8iATdVm4uwjbRciXbFVyGdZpOVS1C8/hNcVmxR
  '';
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
    matchBlocks."tangled.org" = {
      identityFile = "${tangledKey}";
      identitiesOnly = true;
    };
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
