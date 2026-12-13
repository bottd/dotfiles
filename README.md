# dotfiles

My personal nix flake.

## Targets

### Home Manager only (`sh`)

Config for remote Linux machines, home-manager only

```sh
nix run github:nix-community/home-manager/release-26.11 -- switch --flake .#sh
```

### NixOS (Linux)

I have a configuration for my gaming desktop:

```bash

sudo nixos-rebuild switch --flake .#desktop
```

e-ink desktop using [Dasung Paperlike](https://shop.dasung.com/)

```sh
sudo nixos-rebuild switch --flake .#eink
```

my [GPD Pocket 4](https://gpd.hk/gpdpocket4):

```sh
sudo nixos-rebuild switch --flake .#pocket
```

### MacOS

My personal MacBook uses [nix-darwin](https://github.com/nix-darwin/nix-darwin):

```bash
darwin-rebuild switch --flake .#macbook
```

## Manual Setup

### Tresorit

Uses [nix-tresorit](https://github.com/p15r/nix-tresorit) for the FHS launcher
and desktop entry (not autostarted; not on the pocket). Run the installation
script once to install the upstream client:

```bash
nix run ~/dotfiles#tresorit-install
```
