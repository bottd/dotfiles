``attr:
title "Tresorit"
kind "tool"
layer "home/linux"
layer "scripts"
``

# Tresorit

Tresorit ships a self-updating binary that expects an ordinary Linux
filesystem. Nix provides the FHS environment to run it in and a launcher. The
client itself is installed once, by hand, into the home directory. It is not
started at login, because [Syncthing](syncthing.mg) does the everyday syncing
now.

## Launcher

``nix:file="home/linux/tresorit.nix":
{
  config,
  pkgs,
  inputs,
  system,
  ...
}:
let
  tresorit-fhs = inputs.nix-tresorit.packages.${system}.default;
  tresorit-launcher = pkgs.writeShellScriptBin "tresorit-fhs-launch" ''
    if [ ! -x "$HOME/.local/share/tresorit/tresorit" ]; then
      printf '%s\n' "Tresorit is not installed. Run 'nix run ~/dotfiles#tresorit-install' first." >&2
      exit 1
    fi

    export QT_QPA_PLATFORM=xcb
    export QT_STYLE_OVERRIDE=
    exec ${tresorit-fhs}/bin/tresorit-fhs -c "$HOME/.local/share/tresorit/tresorit --hidden" \
      >> "$HOME/.local/share/tresorit/fhs.log" 2>&1
  '';
  tresorit-desktop-entry = pkgs.writeText "tresorit-fhs.desktop" ''
    [Desktop Entry]
    Type=Application
    Name=Tresorit
    GenericName=Secure file synchronisation
    Exec=${tresorit-launcher}/bin/tresorit-fhs-launch
    TryExec=${tresorit-launcher}/bin/tresorit-fhs-launch
    Icon=${config.home.homeDirectory}/.local/share/tresorit/tresorit.png
    MimeType=x-scheme-handler/tresorit;
    Categories=Network;FileTransfer;
    StartupNotify=true
  '';
in
{
  home.packages = [
    tresorit-fhs
    tresorit-launcher
  ];

  # Installed but not autostarted: chalet syncs with Syncthing now
  # (home/common/syncthing.nix); launch Tresorit from the menu when needed.
  xdg.dataFile."applications/tresorit-fhs.desktop".source = tresorit-desktop-entry;
}
``

## Installer

Run once with ``nix run ~/dotfiles#tresorit-install``. It downloads Tresorit's
installer, answers no to both of its questions, and removes the launcher and
autostart entries the installer leaves behind, since the ones above replace
them.

``janet:file="scripts/tresorit-install.janet":
(import spork/path)
(import spork/sh)

# Tresorit only publishes this unversioned URL, so the installer can't be
# pinned by hash: the pin breaks on their next release. The client self-updates
# after the first run anyway.
(def installer-url "https://installer.tresorit.com/tresorit_installer.run")

(defn main [script & args]
  (def home (os/getenv "HOME"))
  (def dir (string/trim (sh/exec-slurp "mktemp" "-d" (path/join (os/getenv "TMPDIR" "/tmp") "tresorit-install-XXXXXXXX"))))
  (defer (sh/exec "rm" "-rf" dir)
    (def installer (path/join dir "tresorit_installer.run"))
    (print "Downloading the Tresorit installer...")
    (os/execute ["curl" "--fail" "--location" "--proto" "=https" "--progress-bar"
                 "--output" installer installer-url] :px)
    (print "Running the Tresorit installer...")
    (with [proc (os/spawn ["sh" installer] :px {:in :pipe})]
      (ev/write (proc :in) "n\nn\n")
      (ev/close (proc :in))
      (os/proc-wait proc)))
  (each suffix [".local/share/applications/tresorit.desktop"
                ".config/autostart/tresorit.desktop"]
    (sh/rm (path/join home suffix)))
  (print "Done! Launch Tresorit from the application menu."))
``

``nix:file="scripts/tresorit-install.nix":
{ curl, writeJanet }:
writeJanet "tresorit-install" { runtimeInputs = [ curl ]; } (
  builtins.readFile ./tresorit-install.janet
)
``
