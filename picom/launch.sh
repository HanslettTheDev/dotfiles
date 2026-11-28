#!/usr/bin/env bash
# Restart picom so config changes apply
pkill -x picom
while pgrep -x picom >/dev/null; do sleep 0.2; done
picom -b
