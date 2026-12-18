``attr:
title "Tailscale"
kind "tool"
layer "system/common"
layer "system/nixOS"
layer "home/linux"
layer "home/darwin"
``

# Tailscale

Every machine joins the tailnet, and syncthing listens only on it. One concern is
spread over four modules because each layer of the flake can do a different part
of the job. This document is the one place that explains how they fit.

## The daemon

Despite its directory, ``system/common/tailscale.nix`` is imported only by
``system/common/nixos.nix``, so this enables the daemon on NixOS hosts alone. The
macbook gets no nix-managed daemon (see [macOS](#macOS)).

``nix:file="system/common/tailscale.nix":
<<nix:plain>>(tailscale:daemon)
``

``nix:name=daemon:
services.tailscale.enable = true;
``

## NixOS

On NixOS the daemon runs as root. Making the user its operator lets
``tailscale up``, ``set`` and the tray applet work without ``sudo``.

``nix:file="system/nixOS/tailscale.nix":
{
  host,
  username,
  features,
  lib,
  pkgs,
  ...
}:

{
  services.tailscale.extraSetFlags = [ "--operator=${username}" ];

  environment.systemPackages = lib.optionals features.desktopApps [ pkgs.trayscale ];

  <<syncthing-port>>
}
``

Syncthing's sync port opens on ``tailscale0`` and nowhere else, and only on hosts
whose inventory enables syncthing. The LAN firewall stays shut, so a device
that isn't on the tailnet can't see the port.

``nix:name=syncthing-port:
# Syncthing (home/common/syncthing.nix) is reachable on the tailnet only.
networking.firewall.interfaces.tailscale0 = lib.mkIf host.syncthing.enable {
  allowedTCPPorts = [ 22000 ];
  allowedUDPPorts = [ 22000 ];
};
``

## Tray

Linux desktops get the systray from home-manager, which runs it as a user
service tied to the graphical session.

``nix:file="home/linux/tailscale.nix":
<<nix:plain>>(tailscale:tray)
``

``nix:name=tray:
services.tailscale-systray.enable = true;
``

## macOS

The macbook runs Tailscale.app, not a daemon from nix. The app bundles its own
CLI, and a one-line wrapper puts it on ``PATH`` as ``tailscale``, so the command is
the same on every machine.

``nix:file="home/darwin/tailscale.nix":
<<nix:module>>(pkgs, tailscale:wrapper)
``

``nix:name=wrapper:
home.packages = [
  (pkgs.writeShellScriptBin "tailscale" ''
    exec /Applications/Tailscale.app/Contents/MacOS/Tailscale "$@"
  '')
];
``
