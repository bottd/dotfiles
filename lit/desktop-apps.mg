``attr:
title "Desktop applications"
kind "tool"
layer "home/linux"
``

# Desktop applications

The graphical programs on a Linux desktop that need no configuration worth a
document, plus the two that need a line each: sioyek opens PDFs, and
Thunderbird has its one profile.

``nix:file="home/linux/desktop.nix":
{ pkgs, ... }:
{
  home = {
    packages = with pkgs; [
      chromium
      filezilla
      crosspipe
      nautilus
      signal-desktop
    ];
  };

  programs.sioyek.enable = true;

  programs.thunderbird = {
    enable = true;
    profiles.drake.isDefault = true;
  };

  xdg.mimeApps.defaultApplications = {
    "application/pdf" = "sioyek.desktop";
  };
}
``
