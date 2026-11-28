#!/usr/bin/env bash
# Usage: cap.sh left|right HEXCOLOUR   (colour without the #)
# Prints one rounded island end, sized to match the tray icons.
# The glyphs are printed with \u escapes so this file stays plain text.
case "$1" in
  left)  glyph=$'\ue0b6' ;;
  right) glyph=$'\ue0b4' ;;
  *) exit 1 ;;
esac
echo "%{T3}%{F#$2}${glyph}%{F-}%{T-}"
