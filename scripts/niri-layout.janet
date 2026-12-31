(import spork/json)
(import spork/sh)
(import spork/stream)

(def max-visible 3)

(defn parse-line [text]
  (try (json/decode text true true) ([_] nil)))

(defn niri-json [& args]
  (parse-line (try (sh/exec-slurp "niri" "msg" "--json" ;args) ([_] nil))))

(defn niri-action [& args]
  (try
    (let [result (sh/exec-slurp-all "niri" "msg" "action" ;args)]
      (when (= 0 (result :status)) result))
    ([_] nil)))

(defn wide? [output]
  (>= (get-in output [:logical :width] 0)
      (get-in output [:logical :height] 0)))

(defn ws-ids-by-orientation []
  (def orientation-of @{})
  (each output (values (or (niri-json "outputs") {}))
    (put orientation-of (output :name) (if (wide? output) :landscape :portrait)))
  (def ids {:landscape @{} :portrait @{}})
  (each ws (or (niri-json "workspaces") [])
    (when-let [orientation (get orientation-of (ws :output))]
      (put (ids orientation) (ws :id) true)))
  ids)

(defn column-of [w]
  (get-in w [:layout :pos_in_scrolling_layout 0]))

(defn columns [wins]
  (values (group-by (fn [w] (or (column-of w) :unpositioned)) wins)))

(defn all-windows []
  (or (niri-json "windows") []))

(defn tiled [wins]
  (filter (fn [w] (not (get w :is_floating))) wins))

(defn reconcile-all! [ws-ids counts wins]
  (def by-ws
    (group-by (fn [w] (w :workspace_id))
              (filter (fn [w] (get ws-ids (w :workspace_id))) (tiled wins))))
  (each ws-id (keys ws-ids)
    (def cols (columns (get by-ws ws-id [])))
    (def n (length cols))
    (unless (= n (get counts ws-id))
      (when (> n 0)
        (def pct (string (div 100 (min n max-visible)) "%"))
        (each col cols
          (niri-action "set-window-width" pct "--id" (string (get (first col) :id)))))
      (put counts ws-id n))))

(defn stack-side
  "Which neighbouring column the window with id should join: :left, :right or
  nil. Only a window alone in its column joins one, since the niri action
  expels a window that is already stacked."
  [id wins]
  (when-let [w (find (fn [x] (= (x :id) id)) wins)
             column (column-of w)]
    (def counts
      (frequencies (map column-of
                        (filter (fn [x] (= (x :workspace_id) (w :workspace_id))) (tiled wins)))))
    (defn room? [c] (< 0 (get counts c 0) max-visible))
    (when (= 1 (get counts column))
      (cond
        (room? (dec column)) :left
        (room? (inc column)) :right))))

# niri splits a column's height evenly by itself. The columns are read again
# here: the event's may be out of date.
(defn stack! [id]
  (when-let [side (stack-side id (all-windows))]
    (niri-action (string "consume-or-expel-window-" side) "--id" (string id)))
  (niri-action "set-window-width" "100%" "--id" (string id)))

(defn run []
  (with [proc (os/spawn ["niri" "msg" "--json" "event-stream"] :p {:out :pipe})]
    (try
      (do
        (var ws (ws-ids-by-orientation))
        (def counts @{})
        # Window id -> workspace it was last placed on. A window is stacked when
        # it arrives, not on every title change, so moving it by hand sticks.
        (def placed @{})
        (each line (stream/lines (proc :out))
          (def event (or (parse-line line) {}))
          (def ev-type (next event))
          (def payload (get event ev-type))
          (case ev-type
            :WorkspacesChanged
            (set ws (ws-ids-by-orientation))
            :WindowClosed
            (do
              (put placed (get payload :id) nil)
              (reconcile-all! (ws :landscape) counts (all-windows)))
            :WindowOpenedOrChanged
            (do
              (def w (get payload :window))
              (def {:id id :workspace_id ws-id} w)
              (unless (or (nil? ws-id) (= ws-id (get placed id)))
                (put placed id ws-id)
                (when (and (get (ws :portrait) ws-id) (not (get w :is_floating)))
                  (stack! id)))
              (reconcile-all! (ws :landscape) counts (all-windows)))
            nil))
        (os/proc-wait proc)
        nil)
      ([err]
        (protect (os/proc-kill proc))
        (error err)))))

(defn selftest []
  (assert (= nil (parse-line "not json")))
  (assert (= nil (parse-line "null")))
  (assert (= :WindowClosed (next (parse-line `{"WindowClosed":{"id":12}}`))))
  (assert (deep= {:WindowOpenedOrChanged {:window {:id 12}}}
                 (freeze (parse-line `{"WindowOpenedOrChanged":{"window":{"id":12,"layout":null}}}`))))
  (assert (wide? {:logical {:width 1920 :height 1080}}))
  (assert (wide? {:logical {:width 1080 :height 1080}}))
  (assert (wide? {}))
  (assert (not (wide? {:logical {:width 1080 :height 1920}})))
  (assert (= 2 (column-of {:layout {:pos_in_scrolling_layout [2 1]}})))
  (assert (= 0 (column-of {:layout {:pos_in_scrolling_layout [0 1]}})))
  (assert (= nil (column-of (parse-line `{"layout":{"pos_in_scrolling_layout":null}}`))))
  (assert (= nil (column-of nil)))
  (assert (deep= [1 3] (freeze (map (fn [w] (w :id))
                                    (tiled [{:id 1 :is_floating false}
                                            {:id 2 :is_floating true}
                                            {:id 3}])))))
  (assert (empty? (columns [])))
  (def cols (columns [{:id 1 :layout {:pos_in_scrolling_layout [1 1]}}
                      {:id 2 :layout {:pos_in_scrolling_layout [1 2]}}
                      {:id 3 :layout {:pos_in_scrolling_layout [2 1]}}
                      {:id 4} {:id 5}]))
  (assert (= 3 (length cols)))
  (assert (deep= [1 2 2] (freeze (sort (map length cols)))))
  (assert (deep= [1 3 4] (freeze (sort (map (fn [col] (get (first col) :id)) cols)))))
  (defn win [id ws col] {:id id :workspace_id ws :layout {:pos_in_scrolling_layout [col 1]}})
  (assert (= :left (stack-side 2 [(win 1 1 1) (win 2 1 2)])))
  # Already stacked, alone on the workspace, or gone: leave it.
  (assert (nil? (stack-side 2 [(win 1 1 1) (win 2 1 1)])))
  (assert (nil? (stack-side 1 [(win 1 1 1) (win 2 2 2)])))
  (assert (nil? (stack-side 9 [(win 1 1 1)])))
  # A full column: a fourth window starts the next one, a fifth joins that.
  (def full [(win 1 1 1) (win 2 1 1) (win 3 1 1)])
  (assert (nil? (stack-side 4 [;full (win 4 1 2)])))
  (assert (= :right (stack-side 5 [;full (win 5 1 2) (win 4 1 3)])))
  (print "ok"))

(defn main [script & args]
  (if (= "selftest" (first args)) (selftest) (run)))
