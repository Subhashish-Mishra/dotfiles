#!/usr/bin/env bash
# Lock the screen with the custom Quickshell lock screen (~/.config/quickshell/lockscreen).
# Monitors turn off shortly after locking; any input wakes them. Never suspends the machine.
# Safety: if the Quickshell lock exits without a clean unlock (crash, QML error, kill), swaylock takes over,
# so the session is never left locked with no way to unlock it.
#   lock.sh            lock
#   lock.sh --test [s] custom lock screen that auto-unlocks after s seconds (default 30) -- for trying it out
#   lock.sh --swaylock force the plain swaylock
OFF_AFTER=${LOCK_SCREEN_OFF_AFTER:-15}
MARKER="${XDG_RUNTIME_DIR:-/tmp}/qs-lock-unlocked"
pgrep -x swaylock >/dev/null && exit 0
pgrep -f '^qs -c lockscreen' >/dev/null && exit 0

swayidle -w timeout "$OFF_AFTER" 'swaymsg "output * power off"' \
              resume 'swaymsg "output * power on"' &
IDLE=$!

if [ "$1" = "--swaylock" ]; then
    swaylock
else
    rm -f "$MARKER"
    if [ "$1" = "--test" ]; then export LOCK_TEST_SECONDS="${2:-30}"; fi
    qs -c lockscreen
    # no clean-unlock marker => something went wrong; make sure an unlocker is still running
    [ -e "$MARKER" ] || swaylock
fi

kill "$IDLE" 2>/dev/null
swaymsg 'output * power on' >/dev/null
