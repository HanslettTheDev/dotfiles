#!/usr/bin/env bash
# Laptop only: use just the HDMI screen when plugged in, else the built-in screen.
# Does nothing on a desktop (no built-in screen).

apply() {
  local query internal external out
  query=$(xrandr --query)
  internal=$(awk '/ connected/ && $1 ~ /^(eDP|LVDS)/ {print $1; exit}' <<<"$query")
  [ -z "$internal" ] && return
  external=$(awk '/ connected/ && $1 ~ /^HDMI/ {print $1; exit}' <<<"$query")

  if [ -n "$external" ]; then
    xrandr --output "$external" --auto --primary --output "$internal" --off
  else
    xrandr --output "$internal" --auto --primary
    for out in $(awk '/ disconnected/ && $1 ~ /^HDMI/ {print $1}' <<<"$query"); do
      xrandr --output "$out" --off
    done
  fi
  nitrogen --restore
  "$HOME/.config/polybar/launch.sh"
}

# keep only one copy running across i3 restarts
pidfile="${XDG_RUNTIME_DIR:-/tmp}/monitors.pid"
[ -f "$pidfile" ] && kill "$(cat "$pidfile")" 2>/dev/null
echo $$ >"$pidfile"

last=""
while true; do
  now=$(cat /sys/class/drm/card*-*/status 2>/dev/null | tr '\n' ' ')
  if [ "$now" != "$last" ]; then apply; last=$now; fi
  sleep 3
done
