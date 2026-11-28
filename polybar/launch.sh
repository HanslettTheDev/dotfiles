#!/usr/bin/env bash
# Icons are written as codes so they survive copy and paste
export CAP_L=$'\U0000e0b6' CAP_R=$'\U0000e0b4'
export I_CPU=$'\U000f0ee0' I_RAM=$'\U000f035b' I_DISK=$'\U000f02ca'
export I_BATTERY=$'\U000f0079' I_CHARGING=$'\U000f0084'
export I_ETH=$'\U000f0200' I_WIFI=$'\U000f05a9' I_WIFI_OFF=$'\U000f05aa'
export I_VOL_LOW=$'\U000f057f' I_VOL_MID=$'\U000f0580' I_VOL_HIGH=$'\U000f057e'
export I_MUTED=$'\U000f0581' I_POWER=$'\U000f0425'

# SSD or HDD label for the disk module (falls back to DISK if it cannot tell)
DISK_TYPE=DISK
rota=$(lsblk -sndo ROTA "$(findmnt -no SOURCE / 2>/dev/null)" 2>/dev/null | head -1 | tr -d ' ')
[ "$rota" = "0" ] && DISK_TYPE=SSD
[ "$rota" = "1" ] && DISK_TYPE=HDD
export DISK_TYPE

# polybar only expands ${env:...} when it is the whole value, so strings that mix
# icons with formatting are built here. The hex colours match [colors] in config.ini.
block=$'\u2588\u2588'
export CPU_PREFIX="${I_CPU}%{F#8a9da6} CPU%{F-}"
export RAM_PREFIX="${I_RAM}%{F#8a9da6} RAM%{F-}"
export DISK_PREFIX="${I_DISK}%{F#8a9da6} ${DISK_TYPE}%{F-}"
export WS_FOCUSED="%{B#e60b1217}%{O45}%{O-45}%{B-}%{T4}%{F#6fb3c4}${CAP_L}${block}%{F-}%{T-}%{O-13}%{F#08131a}%icon%%{F-}%{O1}%{T4}%{F#6fb3c4}${CAP_R}%{F-}%{T-}%{B#e60b1217}"

# one launch at a time
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/polybar.lock"
flock 9

killall -q polybar
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done
polybar main >/tmp/polybar.log 2>&1 9>&- &
