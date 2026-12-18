``attr:
title "Bitwarden"
kind "tool"
layer "home/desktop"
``

# Bitwarden

The password manager, as the ``rbw`` command everywhere and the desktop
application where there is a desktop. The application is also the SSH agent.

## Module

``nix:file="home/desktop/bitwarden.nix":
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
  <<packages>>

  <<ssh>>

  <<rbw>>
}
``

``nix:name=packages:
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
``

## SSH agent

``SSH_AUTH_SOCK`` points at Bitwarden's socket. A session variable only reaches
shells, so on macOS a launch agent sets it for graphical programs as well.

``nix:name=ssh:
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
``

## rbw

``nix:name=rbw:
xdg.configFile."rbw/config.json".text = builtins.toJSON {
  email = "me@drake.dev";
  pinentry = lib.getExe pkgs.pinentry-curses;
};
``
