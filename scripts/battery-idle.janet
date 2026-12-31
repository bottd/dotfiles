# Dims, blanks, then sleeps an idle machine, counting only time on battery.
#
# hosts/pocket/home.nix runs this as a user service that Noctalia starts after
# a minute without input and stops on activity. Noctalia's own idle timers fire
# once and can't see the charger, so a machine unplugged while already idle
# would stay awake until the battery died; this keeps checking.

(def tick 10)
(def dim-at 60)
(def off-at 120)
(def sleep-at 600)

(defn next-elapsed
  "Idle seconds on battery after one more check; the charger resets them."
  [elapsed ac? seconds]
  (if ac? 0 (+ elapsed seconds)))

(defn due
  "What to do when idle time on battery goes from before to now."
  [before now]
  (seq [[at action] :in [[dim-at :dim] [off-at :off] [sleep-at :sleep]]
        :when (and (< before at) (>= now at))]
    action))

(defn run [& args]
  (zero? (try (os/execute args :p) ([_] 1))))

(defn on-ac? [] (run "systemd-ac-power"))

(defn flag [] (string (os/getenv "XDG_RUNTIME_DIR") "/battery-idle-dimmed"))

# The flag keeps a second dim from saving the dimmed level as the one to restore.
(defn dim []
  (unless (os/stat (flag))
    (spit (flag) "")
    (run "brightnessctl" "-q" "-s" "set" "10%")))

(defn restore []
  (when (os/stat (flag))
    (run "brightnessctl" "-q" "-r")
    (os/rm (flag)))
  (run "noctalia" "msg" "dpms-on"))

(defn act [action]
  (case action
    :dim (dim)
    :off (run "noctalia" "msg" "dpms-off")
    :sleep (run "systemctl" "suspend-then-hibernate")))

(defn watch []
  (var elapsed 0)
  # The minute that passed before Noctalia started this.
  (var seconds dim-at)
  (forever
    (def now (next-elapsed elapsed (on-ac?) seconds))
    (def actions (due elapsed now))
    (each action actions (act action))
    # Start over after a sleep, so a wake-up isn't put straight back.
    (set elapsed (if (index-of :sleep actions) 0 now))
    (set seconds tick)
    (os/sleep tick)))

(defn selftest []
  (assert (= 70 (next-elapsed 60 false 10)))
  (assert (= 0 (next-elapsed 590 true 10)))
  (assert (deep= @[:dim] (due 0 60)))
  (assert (deep= @[] (due 60 70)))
  (assert (deep= @[:off] (due 110 120)))
  (assert (deep= @[:sleep] (due 590 600)))
  (assert (deep= @[] (due 0 0)))
  (print "ok"))

(defn main [script & args]
  (case (first args)
    "selftest" (selftest)
    "restore" (restore)
    (watch)))
