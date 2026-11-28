#!/usr/bin/env bash
# Icons are written as codes so they survive copy and paste
export CAP_L=$'\U0000e0b6' CAP_R=$'\U0000e0b4'
export WS1=$'1;\U000f03a4' WS2=$'2;\U000f03a7' WS3=$'3;\U000f03aa' WS4=$'4;\U000f03ad'
export WS5=$'5;\U000f03b1' WS6=$'6;\U000f03b3' WS7=$'7;\U000f03b6' WS8=$'8;\U000f03b9'
export WS9=$'9;\U000f03bc' WS10=$'10;\U000f0f7d'
export I_CPU=$'\U000f0ee0' I_RAM=$'\U000f035b' I_DISK=$'\U000f02ca'
export I_BATTERY=$'\U000f0079' I_CHARGING=$'\U000f0084'
export I_ETH=$'\U000f0200' I_WIFI=$'\U000f05a9' I_WIFI_OFF=$'\U000f05aa'
export I_VOL_LOW=$'\U000f057f' I_VOL_MID=$'\U000f0580' I_VOL_HIGH=$'\U000f057e'
export I_MUTED=$'\U000f0581' I_POWER=$'\U000f0425'

# one launch at a time
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/polybar.lock"
flock 9

killall -q polybar
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done
polybar main >/tmp/polybar.log 2>&1 9>&- &
