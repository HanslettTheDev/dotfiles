#!/usr/bin/env bash
# Shows a pink pill with the mode name while an i3 mode (resize, save, restore)
# is active, and nothing otherwise. The rounded ends are printed with \u escapes.
pink="#d98a90"
left=$'\ue0b6'
right=$'\ue0b4'

show() {
  case "$1" in
    ""|default) echo "" ;;
    *) echo "%{T5}%{F$pink}${left}%{T-}%{B$pink}%{F#08131a} $1 %{B-}%{T5}%{F$pink}${right}%{T-}%{F-} " ;;
  esac
}

show default
i3-msg -t subscribe -m '["mode"]' | while read -r line; do
  show "$(sed -n 's/.*"change":"\([^"]*\)".*/\1/p' <<<"$line")"
done
