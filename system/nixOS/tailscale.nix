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

  # Syncthing (home/common/syncthing.nix) is reachable on the tailnet only.
  networking.firewall.interfaces.tailscale0 = lib.mkIf host.syncthing.enable {
    allowedTCPPorts = [ 22000 ];
    allowedUDPPorts = [ 22000 ];
  };
}
