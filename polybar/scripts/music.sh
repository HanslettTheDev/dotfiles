#!/usr/bin/env bash
# Prints "artist - title" in its own island, or nothing when no player is active
player="" state=""
for p in $(playerctl -l 2>/dev/null); do
  s=$(playerctl -p "$p" status 2>/dev/null)
  if [ "$s" = "Playing" ]; then player=$p state=$s; break; fi
  if [ "$s" = "Paused" ] && [ -z "$player" ]; then player=$p state=$s; fi
done
[ -z "$player" ] && exit 0

text=$(playerctl -p "$player" metadata --format '{{artist}} - {{title}}' 2>/dev/null)
text=${text# - }
[ -z "$text" ] && exit 0
[ "${#text}" -gt 32 ] && text="${text:0:31}..."
text=${text//%\{/% \{}   # stop song titles being read as bar formatting

icon=$'\U000f075a'
[ "$state" = "Paused" ] && icon=$'\U000f03e4'
bg="#e60b1217"
printf '%%{T5}%%{F%s}%s%%{F-}%%{T-}' "$bg" $'\U0000e0b6'
printf '%%{B%s} %%{F#d98a90}%s%%{F-} %s %%{B-}' "$bg" "$icon" "$text"
printf '%%{T5}%%{F%s}%s%%{F-}%%{T-}\n' "$bg" $'\U0000e0b4'
