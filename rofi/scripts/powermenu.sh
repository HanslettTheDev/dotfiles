#!/usr/bin/env bash
# Alt+Shift+P and the bar's power button open this menu.

rofi_menu() { rofi -dmenu -i -no-custom -p "$1" -theme-str "listview { lines: $2; }"; }

confirm() {
  [ "$(printf 'No\nYes\n' | rofi_menu "$1?" 2)" = "Yes" ]
}

choice=$(printf 'Lock\nLog out\nSuspend\nReboot\nShut down\n' | rofi_menu power 5)

case "$choice" in
  "Lock")      loginctl lock-session ;;
  "Log out")   confirm "log out"  && i3-msg exit ;;
  "Suspend")   systemctl suspend ;;
  "Reboot")    confirm "reboot"   && systemctl reboot ;;
  "Shut down") confirm "shut down" && systemctl poweroff ;;
esac
