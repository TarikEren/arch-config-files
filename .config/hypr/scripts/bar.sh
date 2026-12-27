#!/usr/bin/env bash
# Runs quickshell and restarts it when it crashes. Starts waybar instead when
# quickshell keeps failing. Run it again to go back to quickshell.

MAX_FAILURES=3  # in a row, before waybar takes over
STABLE_AFTER=60 # seconds without a crash until the count starts over
LOG="$HOME/.cache/quickshell.log"

if pgrep -u "$USER" -x quickshell >/dev/null; then
    echo "quickshell is already running"
    exit 0
fi
pkill -u "$USER" -x waybar

: >"$LOG"
failures=0
while ((failures < MAX_FAILURES)); do
    started=$SECONDS
    quickshell >>"$LOG" 2>&1
    code=$?

    # Stopped on purpose: "qs kill", Ctrl+C or pkill
    case $code in 0 | 130 | 143) exit 0 ;; esac
    # The session ended
    [ -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ] || exit 0

    ((SECONDS - started >= STABLE_AFTER)) && failures=0
    failures=$((failures + 1))
    echo "[bar.sh] quickshell exited with code $code, failure $failures of $MAX_FAILURES" >>"$LOG"
    sleep 1
done

notify-send -u critical "Quickshell keeps failing" "Using waybar instead. See $LOG" &
exec waybar
