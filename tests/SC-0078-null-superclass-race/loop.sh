# Sourced by run.sh and tests/static-sdk/run-repros.sh.
# loop <label> <stop after this many crashes, 0 = never> <runs> <program>: sets crashes (signal 11), other (any other failure), runs. Gives up after 20 crashes or 5 other failures.
loop() {
  local label="$1" stop="$2" max="$3" program="$4" out rc; crashes=0; other=0; runs=0
  while [ "$runs" -lt "$max" ]; do
    runs=$((runs + 1)); out=$(timeout 60 "$program" 2>&1); rc=$?
    if [ "$rc" = 139 ]; then crashes=$((crashes + 1)); echo "$label: run $runs crashed (signal 11)"; [ "$crashes" != "$stop" ] && [ "$crashes" -lt 20 ] || break
    elif [ "$rc" != 0 ] || [ "$out" != "survived 400 types" ]; then other=$((other + 1)); echo "$label: run $runs exit $rc: $(tail -1 <<<"$out" | cut -c1-200)"; [ "$other" -lt 5 ] || break; fi
  done 2>/dev/null
  echo "$label: $crashes of $runs runs crashed, $other other failures"
}
