#!/usr/bin/env bash
# ptt-cancel.sh — push-to-talk, abort (Super+BackSpace, i.e. Backspace while
# Super+Y is held). Throws the take away: nothing is transcribed or typed.
#
# Works at either stage of a take:
#   - still recording -> the recorder is killed and its WAV deleted, so the
#     Super+Y release that follows finds no take and exits
#   - already released, whisper running -> the cancel flag makes ptt-stop.sh
#     drop the text instead of typing it
# ptt-start.sh clears the flag when the next take begins.

set -u

RUN=${XDG_RUNTIME_DIR:-/tmp}
PIDFILE=$RUN/ptt.pid
LOCK=$RUN/ptt.lock
CANCEL=$RUN/ptt.cancel
WAV=/tmp/ptt.wav

: >"$CANCEL"                    # first, so an in-flight ptt-stop.sh sees it

exec 9>"$LOCK"
flock -w 2 9 || exit 1
if [[ -s $PIDFILE ]]; then
    pid=$(<"$PIDFILE")
    rm -f "$PIDFILE"
    kill -TERM "$pid" 2>/dev/null
    for _ in $(seq 100); do kill -0 "$pid" 2>/dev/null || break; sleep 0.01; done
    kill -0 "$pid" 2>/dev/null && kill -KILL "$pid" 2>/dev/null
    rm -f "$WAV"
fi
exec 9>&-

notify-send -a ptt -t 1500 "Dictation" "Cancelled"
exit 0
