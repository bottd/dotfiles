(import spork/sh)

# Runs at every Plasma login (home/linux/plasma.nix autostarts it). Kiri keeps
# its mode in kwinrc ([Plugins] kiriEnabled): with no mode chosen yet this
# starts Kiri mode, and after that the Meta+Ctrl+Shift+K choice sticks. The
# niri config's binds and theme are imported again on each login, so a
# light/dark switch reaches Kiri too, and the keys of plasma.nix's command
# shortcuts are written back.

(defn ini-value
  "The value of key in [group] of a KConfig file's text, or nil."
  [text group key]
  (def header (string "[" group "]"))
  (def prefix (string key "="))
  (var current nil)
  (var found nil)
  (each line (string/split "\n" text)
    (def l (string/trim line))
    (cond
      (string/has-prefix? "[" l) (set current l)
      (and (= current header) (string/has-prefix? prefix l))
      (set found (string/slice l (length prefix)))))
  found)

(defn mode-chosen? [kwinrc]
  (not (nil? (ini-value kwinrc "Plugins" "kiriEnabled"))))

# As in rebuild.janet: an empty variable counts as unset.
(defn xdg-home [variable fallback]
  (def value (os/getenv variable ""))
  (if (empty? value) (string (os/getenv "HOME") "/" fallback) value))

(defn slurp-or-empty [path]
  (try (string (slurp path)) ([_] "")))

(defn command-bind?
  "Whether name is one of home/linux/plasma.nix's command shortcut files."
  [name]
  (and (string/has-prefix? "kiri-bind-" name) (string/has-suffix? ".desktop" name)))

(defn command-binds
  "[[file key] ...] for the command shortcut files in dir."
  [dir]
  (seq [name :in (try (os/dir dir) ([_] @[]))
        :when (command-bind? name)
        :let [key (ini-value (slurp-or-empty (string dir "/" name)) "Desktop Entry" "X-KDE-Shortcuts")]
        :when key]
    [name key]))

(defn wallpaper-script
  "Plasma shell JS that puts landscape on wide screens and portrait on tall ones."
  [landscape portrait]
  (string
    "desktops().forEach(function (d) {"
    " var g = screenGeometry(d.screen);"
    " d.wallpaperPlugin = 'org.kde.image';"
    " d.currentConfigGroup = ['Wallpaper', 'org.kde.image', 'General'];"
    " d.writeConfig('Image', 'file://' + (g.height > g.width ? '" portrait "' : '" landscape "'));"
    " });"))

(def remove-panels-script "panels().forEach(function (p) { p.remove(); });")

(defn run-plasma-script
  "Autostart can beat plasmashell onto the bus, so retry for a while."
  [script]
  (var done false)
  (var tries 0)
  (while (and (not done) (< tries 30))
    (set done (zero? (os/execute ["dbus-send" "--session" "--dest=org.kde.plasmashell"
                                  "--type=method_call" "--print-reply=literal"
                                  "/PlasmaShell" "org.kde.PlasmaShell.evaluateScript"
                                  (string "string:" script)] :p)))
    (unless done (os/sleep 1))
    (++ tries)))

(defn set-wallpaper [landscape portrait]
  (run-plasma-script (wallpaper-script landscape (or portrait landscape))))

(defn set-launch-key
  "Sets a .desktop service's launch key; kglobalaccel reads it at login."
  [service key]
  (sh/exec "kwriteconfig6" "--file" "kglobalshortcutsrc"
           "--group" "services" "--group" service
           "--key" "_launch" key))

(defn setup [niri-config &opt landscape portrait]
  (unless (mode-chosen? (slurp-or-empty (string (xdg-home "XDG_CONFIG_HOME" ".config") "/kwinrc")))
    (sh/exec "kiri-mode" "kiri" "--no-osd"))
  # The program binds are home/linux/plasma.nix's: most niri ones call
  # Quickshell or swaylock, which don't run under Plasma.
  (when (and niri-config (os/stat niri-config))
    (sh/exec "niri2kiri" niri-config "--apply" "--no-spawn"))
  # System Settings' default Meta+I would clash with the niri bind
  # (previous desktop).
  (set-launch-key "systemsettings.desktop" "none")
  # X-KDE-Shortcuts is only a default: a key that was taken when kglobalaccel
  # first saw the file is dropped and stays dropped. Writing the key itself
  # makes the file win, from the next login on.
  (each [name key] (command-binds (string (xdg-home "XDG_DATA_HOME" ".local/share") "/applications"))
    (set-launch-key name key))
  (when landscape (set-wallpaper landscape portrait)))

(defn selftest []
  (def rc "[Desktops]\nNumber=1\n\n[Plugins]\nslideEnabled=false\nkiriEnabled=false\n\n[Script-kiri]\nkiriEnabled=true\n")
  (assert (= "false" (ini-value rc "Plugins" "kiriEnabled")))
  (assert (= "1" (ini-value rc "Desktops" "Number")))
  (assert (nil? (ini-value rc "Plugins" "kiri")))
  (assert (nil? (ini-value rc "Windows" "FocusPolicy")))
  (assert (mode-chosen? rc))
  (assert (not (mode-chosen? "[Plugins]\nslideEnabled=false\n[Script-kiri]\nkiriEnabled=true\n")))
  (assert (not (mode-chosen? "")))
  (assert (= "true" (ini-value "[Plugins]\r\n  kiriEnabled=true  \r\n" "Plugins" "kiriEnabled")))
  (assert (command-bind? "kiri-bind-journal.desktop"))
  (assert (not (command-bind? "pocket-key-overlay.desktop")))
  (assert (not (command-bind? "kiri-bind-journal.desktop.bak")))
  (assert (empty? (command-binds "/nonexistent")))
  (def js (wallpaper-script "/w/land.png" "/w/port.png"))
  (assert (string/find "'/w/port.png' : '/w/land.png'" js))
  (print "ok"))

(defn main [script & args]
  (case (first args)
    "selftest" (selftest)
    # Strips Plasma's panels; hosts/pocket/home.nix runs it at login.
    "no-panels" (run-plasma-script remove-panels-script)
    (setup ;args)))
