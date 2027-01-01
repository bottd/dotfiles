# Splits each screen evenly between its columns, up to three; more scroll.
# On an output with biri's `main-axis "vertical"` a column is a row, and its
# "width" the height, so the same actions stack windows on a portrait monitor.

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

(defn column-of [w]
  (get-in w [:layout :pos_in_scrolling_layout 0]))

(defn columns [wins]
  (values (group-by (fn [w] (or (column-of w) :unpositioned)) wins)))

(defn tiled [wins]
  (filter (fn [w] (not (get w :is_floating))) wins))

(defn plan
  "The niri actions for every workspace whose column count changed; updates
  counts."
  [counts wins]
  (def by-ws (group-by (fn [w] (w :workspace_id)) (tiled wins)))
  (def actions @[])
  (each ws-id (distinct [;(keys counts) ;(keys by-ws)])
    (def ws-wins (get by-ws ws-id []))
    (def cols (columns ws-wins))
    (def n (length cols))
    (unless (= n (get counts ws-id))
      (put counts ws-id (if (> n 0) n))
      (def width (string (div 100 (min n max-visible)) "%"))
      (each col cols
        (array/push actions ["set-window-width" width "--id" (string (get (first col) :id))]))
      # Resizing leaves the view where it was, with columns that would now fit
      # still off-screen. Focusing the one that should come first scrolls to it.
      (when-let [focused (find (fn [w] (get w :is_focused)) ws-wins)
                 column (column-of focused)]
        (def leftmost (max 1 (- column (dec max-visible))))
        (when-let [anchor (find (fn [w] (= leftmost (column-of w))) ws-wins)]
          (when (> n 1)
            (each w [anchor focused]
              (array/push actions ["focus-window" "--id" (string (w :id))])))))))
  actions)

(defn reconcile! [counts]
  # A failed query must not look like every window closing.
  (when-let [wins (niri-json "windows")]
    (each action (plan counts wins)
      (niri-action ;action))))

(defn run []
  (with [proc (os/spawn ["niri" "msg" "--json" "event-stream"] :p {:out :pipe})]
    (try
      (do
        (def counts @{})
        (each line (stream/lines (proc :out))
          (case (next (or (parse-line line) {}))
            :WindowClosed (reconcile! counts)
            :WindowOpenedOrChanged (reconcile! counts)))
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
  (def counts @{})
  (defn planned [& wins]
    (freeze (sort (map (fn [[_ width _ id]] [(scan-number id) width]) (plan counts wins)))))
  (assert (deep= [[1 "100%"]] (planned (win 1 1 1))))
  # Nothing new, so a manual resize is left alone.
  (assert (deep= [] (planned (win 1 1 1))))
  (assert (deep= [[1 "50%"] [2 "50%"]] (planned (win 1 1 1) (win 2 1 2))))
  # Moving a window to another workspace resizes both.
  (assert (deep= [[1 "100%"] [2 "100%"]] (planned (win 1 1 1) (win 2 2 1))))
  (assert (deep= [[1 "33%"] [2 "33%"] [3 "33%"] [4 "33%"]]
                 (planned ;(map (fn [i] (win i 1 i)) [1 2 3 4]))))
  # An emptied workspace starts over.
  (assert (deep= [] (planned)))
  (assert (deep= [[5 "100%"]] (planned (win 5 1 1))))
  # Only the focused workspace scrolls, to end on the focused column.
  (defn focuses [& wins]
    (freeze (seq [[name _ id] :in (plan @{} wins) :when (= name "focus-window")] id)))
  (defn focused [w] (merge w {:is_focused true}))
  (assert (deep= ["1" "2"] (focuses (focused (win 2 1 2)) (win 1 1 1))))
  (assert (deep= [] (focuses (win 1 1 1) (win 2 1 2))))
  (assert (deep= [] (focuses (focused (win 1 1 1)) (win 2 2 1) (win 3 2 2))))
  (assert (deep= ["2" "4"] (focuses (win 1 1 1) (win 2 1 2) (win 3 1 3) (focused (win 4 1 4)))))
  (print "ok"))

(defn main [script & args]
  (if (= "selftest" (first args)) (selftest) (run)))
