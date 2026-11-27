#!/usr/bin/env bash
# Prints a complete island while a player is running, and nothing otherwise,
# so polybar hides the whole island when there is no music.
island="#d90f1a20"
status=$(playerctl status 2>/dev/null) || exit 0
[ "$status" = "Stopped" ] && exit 0

text=$(playerctl metadata --format '{{ artist }} — {{ title }}' 2>/dev/null)
text=${text# — }
[ -z "$text" ] && exit 0
[ ${#text} -gt 38 ] && text="${text:0:37}…"
text=${text//%/%%}

color="#d8dee2"
[ "$status" = "Paused" ] && color="#8a9da6"

echo "%{T2}%{F$island}%{T-}%{B$island}%{F#6fb3c4}  %{F$color}$text %{B-}%{T2}%{F$island}%{T-}%{F-}"
