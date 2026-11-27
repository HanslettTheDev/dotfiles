#!/usr/bin/env bash
# Restart polybar. i3 runs this on every start and restart.
pkill -x polybar 2>/dev/null
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

# Laptop only: use the bar with a battery island when a battery exists
bar=main
for b in /sys/class/power_supply/BAT*; do
  [ -e "$b" ] || continue
  bar=laptop
  export BATTERY="$(basename "$b")"
done
for a in /sys/class/power_supply/*; do
  [ "$(cat "$a/type" 2>/dev/null)" = "Mains" ] && export ADAPTER="$(basename "$a")"
done

# One bar per connected monitor (only the first bar gets the tray)
for name in $(polybar --list-monitors | cut -d: -f1); do
  MONITOR="$name" polybar --reload "$bar" >"/tmp/polybar-$name.log" 2>&1 &
done
