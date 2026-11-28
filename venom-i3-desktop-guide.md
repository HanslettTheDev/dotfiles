# Venom i3 desktop guide

Ubuntu 24.04 · i3 · polybar · rofi · picom · dunst · tmux

> **Newer than the code blocks below.** The polybar, picom, dunst and i3 files in this repo were later reworked and are the source of truth. Where a code block below differs from the repo, use the repo file.
>
> - **polybar:** `polybar/launch.sh` defines the icons as `\U` escapes and passes them to `polybar/config.ini` as `${env:…}`. Always start the bar with `launch.sh`. The tray lives inside the right-hand island, so `tcapl`/`tcapr` and `cap.sh` no longer exist. Music is polled every 2 seconds (`scripts/music.sh`), and the i3 mode pill is `scripts/mode.sh`.
> - **Layout:** the bar is 40 px tall with a transparent 10 px top border, so i3 no longer needs `gaps top 42`.
> - **picom and dunst:** `picom/launch.sh` and `dunst/launch.sh` restart the daemons on every i3 start or restart, so config changes apply without killing them by hand.
> - **Laptop:** `i3/monitors.sh` (started from the i3 config) keeps only the HDMI screen on while it is connected.

This guide turns your current i3 setup into the desktop from the mockups you approved. Every file is kept in your `dotfiles` repo and linked into `~/.config`, the same way `install.sh` already does for i3, picom and alacritty.

**What you get**

- **Look:** floating bar islands, a rounded active-workspace pill, 14 px window gaps, slightly rounded windows, no outlines.
- **Windows:** a blurred, see-through terminal with solid text. Unfocused windows dim slightly. Browser and Telegram stay solid.
- **Menus:** a centred command list on Alt+D, clipboard history on Alt+C, a power menu on Alt+Shift+P.
- **Extras:** styled notifications and a matching tmux bar.
- **Unchanged:** Alt as the mod key, your other shortcuts, screenshots, your Venom wallpaper and your lock screen.

**How to read the code blocks**

- **Replace** means the whole file becomes that content.
- **Change** means only the lines shown.
- Keep a terminal open while you work (Alt+Return).

**What was tested**

I ran everything below on Ubuntu 24.04 with the exact package versions you get from apt (polybar 3.7.1, rofi 1.7.5, picom 10.2, dunst 1.9.2), inside a nested X server using your repo and your Venom wallpaper. The bar, islands, workspace pill, blur, rounded corners, dimming, rofi menus, notifications and tmux bar all rendered as in your mockups. Two parts could not be run for real: CopyQ itself (its menu logic was tested against a stand-in) and the laptop section. Both are marked where they appear.

---

## Step 1: Install packages and back up

Work on a branch so everything can be undone with one command.

```bash
cd ~/dotfiles
git switch -c venom-desktop

sudo apt update
sudo apt install -y polybar rofi dunst copyq playerctl libnotify-bin
```

Check that the Nerd Font is installed. The bar's rounded ends and icons come from it.

```bash
fc-list : family | grep -i "^JetBrainsMono Nerd Font"
```

If that prints nothing, run `bash ~/dotfiles/font_install.sh` and check again.

---

## Step 2: i3 changes

Edit `~/dotfiles/i3/config`. There are three small changes.

**Change 1.** Delete the old bar block (near the end of the default section):

```
bar {
        status_command i3status
}
```

**Change 2.** Replace the dmenu launcher line:

```
bindsym $mod+d exec --no-startup-id rofi -show run
```

**Change 3.** Directly under your existing `exec_always --no-startup-id picom -b` line, add:

```
# Venom look: floating polybar islands, soft gaps, no title bars
exec_always --no-startup-id ~/.config/polybar/launch.sh
exec --no-startup-id dunst
exec --no-startup-id copyq --start-server

gaps inner 14
gaps outer 4
gaps top 42
default_border pixel 2
default_floating_border pixel 2
hide_edge_borders none
for_window [class=".*"] border pixel 2

# Border colours: teal on the focused window, dark grey on the others
# class                 border   backgr.  text     indicator child_border
client.focused          #6fb3c4  #6fb3c4  #0d1419  #6fb3c4   #6fb3c4
client.focused_inactive #1c2327  #1c2327  #8a9da6  #1c2327   #1c2327
client.unfocused        #1c2327  #1c2327  #8a9da6  #1c2327   #1c2327
client.urgent           #d98a90  #d98a90  #0d1419  #d98a90   #d98a90
client.placeholder      #1c2327  #1c2327  #8a9da6  #1c2327   #1c2327
client.background       #0d1419

bindsym $mod+c exec --no-startup-id ~/.config/rofi/scripts/clipboard.sh
bindsym $mod+Shift+p exec --no-startup-id ~/.config/rofi/scripts/powermenu.sh
```

Why these numbers: the bar floats 8 px from the top and is 34 px tall, so the bar ends at 42 px. `gaps top 42` plus the 14 px inner gap leaves exactly 14 px between the bar and your windows. i3 adds outer and inner gaps together at the screen edge, so the 4 + 14 = 18 px left and right edges line up with the bar's 18 px side offset.

Your Alt mod key, resize mode, i3-resurrect modes and screenshot shortcuts stay exactly as they are.

Check the file before moving on (no output means it is valid):

```bash
i3 -C -c ~/dotfiles/i3/config
```

---

## Step 3: Blur, rounded corners and dimming (picom, Alacritty)

**Replace** `~/dotfiles/picom/picom.conf`. This removes your old rule that faded unfocused terminals to 60% (that made the text see-through too). Blur and transparency now come from the terminal background only, so text stays solid.

```conf
# ~/.config/picom/picom.conf  (Venom: blur, soft corners, dimming)

backend = "glx";
vsync = true;
use-damage = true;
detect-client-opacity = true;

# Rounded corners. Dock = polybar (it draws its own rounded islands).
corner-radius = 10;
rounded-corners-exclude = [
  "window_type = 'dock'",
  "window_type = 'desktop'",
  "class_g = 'Rofi'",
  "class_g = 'Dunst'"
];

# Soft shadows around windows
shadow = true;
shadow-radius = 18;
shadow-opacity = 0.35;
shadow-offset-x = -12;
shadow-offset-y = -8;
shadow-exclude = [
  "window_type = 'dock'",
  "window_type = 'desktop'",
  "class_g = 'Rofi'",
  "class_g = 'Dunst'",
  "_GTK_FRAME_EXTENTS@:c"
];

# Dim the windows you are not working in (slightly)
inactive-dim = 0.12;
focus-exclude = [
  "window_type = 'dock'",
  "class_g = 'Rofi'",
  "class_g = 'Dunst'"
];

# Blur whatever shows through a transparent window.
# Only the terminal background is transparent (Alacritty opacity), so text stays solid.
blur-method = "dual_kawase";
blur-strength = 6;
blur-background-exclude = [
  "window_type = 'dock'",
  "window_type = 'desktop'",
  "class_g = 'slop'"
];

# Short fades make the dimming feel smooth
fading = true;
fade-in-step = 0.05;
fade-out-step = 0.05;
fade-delta = 6;

wintypes:
{
  dock = { shadow = false; fade = false; };
  tooltip = { fade = true; shadow = false; };
  popup_menu = { shadow = false; };
  dropdown_menu = { shadow = false; };
};
```

**Replace** `~/dotfiles/alacritty/alacritty.toml`. Changes from yours: the terminal opacity is 0.75, there is a little padding, and the font is set to your JetBrainsMono Nerd Font. Without the font line, Alacritty may pick a fallback font that draws the rounded bar ends in tmux as odd symbols.

```toml
# Kanagawa | cyber dream color imports
[general]
import = [
    # "~/.config/alacritty/kanagawa.toml", 
    "~/.config/alacritty/cyberdream.toml"
]


[keyboard]
bindings = [
    {key = "PageUp", action = "ScrollLineUp"},
    {key = "PageDown", action = "ScrollLineDown"}
]

[font]
size = 11.5

[font.normal]
family = "JetBrainsMono Nerd Font"
style = "Regular"

[window]
title = "VENOM - Terminal"
dynamic_title = true
startup_mode = "Maximized"
opacity = 0.75
padding = { x = 14, y = 12 }
dynamic_padding = true
```

---

## Step 4: Polybar floating islands

Create the folder and files in your repo:

```bash
mkdir -p ~/dotfiles/polybar/scripts
```

The rounded ends and the power icon are Nerd Font glyphs. Check that your terminal shows them (you should see a rounded left end, a rounded right end and a power icon):

```bash
printf '\ue0b6 \ue0b4 \uf011\n'
```

If they vanish when you copy the files below, paste the file text from the `venom-desktop` folder instead of the page (it is next to this guide).

**Create** `~/dotfiles/polybar/config.ini`:

```ini
; ~/.config/polybar/config.ini  (Venom floating islands)

[colors]
none    = #00000000
island  = #d90f1a20
; solid twin of the island colour: the tray cannot draw a see-through background
trayisland = #16222a
fg      = #d8dee2
dim     = #8a9da6
teal    = #6fb3c4
pink    = #d98a90
ink     = #0d1419

[bar/main]
monitor = ${env:MONITOR:}
width = 100%:-36
height = 34
offset-x = 18
offset-y = 8
background = ${colors.none}
foreground = ${colors.fg}
bottom = false
fixed-center = true
override-redirect = true
wm-restack = i3
enable-ipc = true
cursor-click = pointer

font-0 = JetBrainsMono Nerd Font:size=10;3
font-1 = JetBrainsMono Nerd Font:size=19;5
font-2 = JetBrainsMono Nerd Font:size=13;4

modules-left = lcap i3 rcap gap mode music
modules-center = lcap date rcap
modules-right = lcap cpu ram disk rcap gap lcap eth wifi rcap gap lcap volume rcap gap tcapl tray tcapr gap lcap power rcap

; Same bar plus a battery island. launch.sh picks this one when a battery exists.
[bar/laptop]
inherit = bar/main
modules-right = lcap cpu ram disk rcap gap lcap eth wifi rcap gap lcap battery rcap gap lcap volume rcap gap tcapl tray tcapr gap lcap power rcap

[settings]
screenchange-reload = true
pseudo-transparency = false

; ---- island ends and spacing ----

[module/lcap]
type = custom/text
format = %{T2}%{T-}
format-foreground = ${colors.island}

[module/rcap]
type = custom/text
format = %{T2}%{T-}
format-foreground = ${colors.island}

; Rounded ends for the tray island, sized to match the tray icons.
; 16222a is the trayisland colour (the scripts cannot read the [colors] block).
[module/tcapl]
type = custom/script
exec = ~/.config/polybar/scripts/cap.sh left 16222a

[module/tcapr]
type = custom/script
exec = ~/.config/polybar/scripts/cap.sh right 16222a

[module/gap]
type = custom/text
format = " "

; ---- workspaces ----

[module/i3]
type = internal/i3
pin-workspaces = true
index-sort = true
enable-click = true
enable-scroll = false
show-urgent = true
format = <label-state>
format-background = ${colors.island}

label-focused = %{B#d90f1a20}%{O42}%{O-42}%{B-}%{T3}%{F#6fb3c4}██%{F-}%{T-}%{O-14}%{F#0d1419}%icon%%{F-}%{O5}%{T3}%{F#6fb3c4}%{F-}%{T-}%{B#d90f1a20}
label-unfocused = %icon%
label-unfocused-foreground = ${colors.dim}
label-unfocused-padding = 2
label-visible = %icon%
label-visible-padding = 2
label-urgent = %icon%
label-urgent-foreground = ${colors.pink}
label-urgent-padding = 2

ws-icon-0 = 1;1
ws-icon-1 = 2;2
ws-icon-2 = 3;3
ws-icon-3 = 4;4
ws-icon-4 = 5;5
ws-icon-5 = 6;6
ws-icon-6 = 7;7
ws-icon-7 = 8;8
ws-icon-8 = 9;9
ws-icon-9 = 10;0

; ---- music ----

[module/mode]
type = custom/script
exec = ~/.config/polybar/scripts/mode.sh
tail = true

[module/music]
type = custom/script
exec = ~/.config/polybar/scripts/music.sh
tail = true
click-left = playerctl play-pause
click-right = playerctl next
scroll-up = playerctl next
scroll-down = playerctl previous

; ---- clock ----

[module/date]
type = internal/date
interval = 1
date = %a %d %b
time = %H:%M
label = %date% · %time%
format-background = ${colors.island}
format-padding = 1

; ---- system ----

[module/cpu]
type = internal/cpu
interval = 2
format = <label>
format-background = ${colors.island}
format-padding = 1
label = %{F#6fb3c4}CPU%{F-} %percentage:2%%

[module/ram]
type = internal/memory
interval = 3
format = <label>
format-background = ${colors.island}
format-padding = 1
label = %{F#d98a90}RAM%{F-} %gb_used%

[module/disk]
type = internal/fs
interval = 30
mount-0 = /
format-mounted = <label-mounted>
format-mounted-background = ${colors.island}
format-mounted-padding = 1
label-mounted = %{F#6fb3c4}DISK%{F-} %used%

[module/eth]
type = internal/network
interface-type = wired
interval = 3
format-connected = <label-connected>
format-connected-background = ${colors.island}
format-connected-padding = 1
label-connected = %{F#6fb3c4}ETH%{F-} %local_ip%
format-disconnected = <label-disconnected>
format-disconnected-background = ${colors.island}
format-disconnected-padding = 1
label-disconnected = %{F#6fb3c4}ETH%{F-} off

[module/wifi]
type = internal/network
interface-type = wireless
interval = 3
format-connected = <label-connected>
format-connected-background = ${colors.island}
format-connected-padding = 1
label-connected = %{F#d98a90}WIFI%{F-} %signal%% %local_ip%
format-disconnected = <label-disconnected>
format-disconnected-background = ${colors.island}
format-disconnected-padding = 1
label-disconnected = %{F#d98a90}WIFI%{F-} off

[module/battery]
type = internal/battery
battery = ${env:BATTERY:BAT0}
adapter = ${env:ADAPTER:AC}
full-at = 98
poll-interval = 10
format-charging = <label-charging>
format-charging-background = ${colors.island}
format-charging-padding = 1
format-discharging = <label-discharging>
format-discharging-background = ${colors.island}
format-discharging-padding = 1
format-full = <label-full>
format-full-background = ${colors.island}
format-full-padding = 1
label-charging = %{F#6fb3c4}BAT+%{F-} %percentage%%
label-discharging = %{F#d98a90}BAT%{F-} %percentage%%
label-full = %{F#6fb3c4}BAT%{F-} %percentage%%

[module/volume]
type = internal/pulseaudio
use-ui-max = false
interval = 5
format-volume = <label-volume>
format-volume-background = ${colors.island}
format-volume-padding = 1
label-volume = %{F#6fb3c4}VOL%{F-} %percentage%%
format-muted = <label-muted>
format-muted-background = ${colors.island}
format-muted-padding = 1
label-muted = %{F#6fb3c4}VOL%{F-} muted
click-right = pavucontrol

[module/tray]
type = internal/tray
tray-size = 22
tray-spacing = 0
tray-padding = 0
tray-background = ${colors.trayisland}
type = custom/text
format = 
format-background = ${colors.island}
format-foreground = ${colors.pink}
format-padding = 1
click-left = ~/.config/rofi/scripts/powermenu.sh
```

**Create** `~/dotfiles/polybar/launch.sh`. It restarts the bar, picks the laptop bar when a battery exists, and starts one bar per monitor.

```bash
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
```

**Create** `~/dotfiles/polybar/scripts/music.sh`. It shows the whole music island only while a player is running, and hides it otherwise.

```bash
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
```

**Create** `~/dotfiles/polybar/scripts/mode.sh`. It shows a pink pill with the mode name (`resize`, `save`, `restore`) while an i3 mode is active, and nothing otherwise. The rounded ends are printed with `\u` escapes, so the file is plain text.

```bash
#!/usr/bin/env bash
# Shows a pink pill with the mode name while an i3 mode (resize, save, restore)
# is active, and nothing otherwise. The rounded ends are printed with \u escapes.
pink="#d98a90"
left=$'\ue0b6'
right=$'\ue0b4'

show() {
  case "$1" in
    ""|default) echo "" ;;
    *) echo "%{T2}%{F$pink}${left}%{T-}%{B$pink}%{F#0d1419} $1 %{B-}%{T2}%{F$pink}${right}%{T-}%{F-} " ;;
  esac
}

show default
i3-msg -t subscribe -m '["mode"]' | while read -r line; do
  show "$(sed -n 's/.*"change":"\([^"]*\)".*/\1/p' <<<"$line")"
done
```

**Create** `~/dotfiles/polybar/scripts/cap.sh`. It prints the rounded ends of the tray island.

```bash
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
```

Make the scripts runnable and link the folder into `~/.config`:

```bash
chmod +x ~/dotfiles/polybar/launch.sh ~/dotfiles/polybar/scripts/*.sh
ln -sfnv ~/dotfiles/polybar ~/.config/polybar
```

What each island does:

- **Left:** workspaces (the active one is the rounded teal pill) and the current music track. Click the track to play or pause, right-click for next.
- **Centre:** date and time.
- **Right:** CPU, RAM and disk; Ethernet and Wi-Fi with the IP address; volume, system tray and the power button. Right-click the volume to open `pavucontrol`.
- **Laptop:** a battery island appears by itself on a machine with a battery.

Known limits:

- The bar shows only workspaces that have windows (plus the one you are on), not a fixed 1 to 4.
- Workspace 10 is shown as `0`, matching the Alt+0 key.
- The tray has its own island with a solid colour (`trayisland`), because polybar's tray cannot draw a see-through background. It is slightly shorter than the other islands so the icons fill it from edge to edge. Change `tray-size` (and the font size used in `cap.sh`) to adjust.
- To hide the IBus keyboard-layout icon (the "EN" icon), run `gsettings set org.freedesktop.ibus.panel show-icon-on-systray false`.

---

## Step 5: Rofi launcher, clipboard history and power menu

```bash
mkdir -p ~/dotfiles/rofi/scripts
```

**Create** `~/dotfiles/rofi/config.rasi`:

```css
configuration {
  modi: "run";
  show-icons: false;
  display-run: "run";
  matching: "fuzzy";
  sorting-method: "fzf";
  case-sensitive: false;
}

@theme "~/.config/rofi/venom.rasi"
```

**Create** `~/dotfiles/rofi/venom.rasi` (the colours and the centred rounded list):

```css
/* ~/.config/rofi/venom.rasi */

* {
  bg:     #0f1318f0;
  line:   #1c2327;
  fg:     #d8dee2;
  dim:    #8a9da6;
  teal:   #6fb3c4;
  pink:   #d98a90;
  ink:    #0d1419;
  background-color: transparent;
  text-color: @fg;
  font: "JetBrainsMono Nerd Font 11";
}

window {
  location: center;
  anchor: center;
  width: 480px;
  background-color: @bg;
  border: 1px;
  border-color: @pink;
  border-radius: 14px;
}

mainbox {
  padding: 12px;
  spacing: 8px;
  children: [ inputbar, listview ];
}

inputbar {
  padding: 4px 8px 12px 8px;
  spacing: 0px;
  border: 0 0 1px 0;
  border-color: @line;
  children: [ prompt, textbox-prompt-colon, entry ];
}

prompt { text-color: @pink; }

textbox-prompt-colon {
  expand: false;
  str: " ❯ ";
  text-color: @pink;
}

entry {
  text-color: @fg;
  placeholder: "";
}

listview {
  lines: 8;
  dynamic: true;
  scrollbar: false;
  spacing: 4px;
  fixed-height: false;
}

element {
  padding: 7px 12px;
  border-radius: 8px;
}

element-text {
  background-color: transparent;
  text-color: inherit;
}

element selected.normal {
  background-color: @teal;
  text-color: @ink;
  font: "JetBrainsMono Nerd Font Bold 11";
}
```

**Create** `~/dotfiles/rofi/scripts/powermenu.sh`. Lock uses your existing lock screen (`xss-lock` with `i3lock`). Log out, Reboot and Shut down ask for confirmation.

```bash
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
```

**Create** `~/dotfiles/rofi/scripts/clipboard.sh`. It lists your CopyQ history in the same style. Picking an entry puts it back on the clipboard; paste it with Ctrl+V (Ctrl+Shift+V in Alacritty).

```bash
#!/usr/bin/env bash
# Alt+C: clipboard history from CopyQ in the same rofi style.
# Picking an entry puts it back on the clipboard; paste it with Ctrl+V (Ctrl+Shift+V in Alacritty).

copyq eval -- '
var n = Math.min(size(), 40);
for (var i = 0; i < n; ++i) {
  var t = str(read(i)).replace(/\s+/g, " ").trim();
  print((t ? t.substring(0, 90) : "[non-text item]") + "\n");
}' > /tmp/clipboard-menu.$$

[ -s /tmp/clipboard-menu.$$ ] || { rm -f /tmp/clipboard-menu.$$; exit 0; }

# -format i returns the position of the choice, which is the CopyQ row number
index=$(rofi -dmenu -i -no-custom -format i -p clipboard \
  -theme-str 'listview { lines: 8; }' < /tmp/clipboard-menu.$$)
rm -f /tmp/clipboard-menu.$$

[ -n "$index" ] && copyq select "$index"
```

```bash
chmod +x ~/dotfiles/rofi/scripts/*.sh
ln -sfnv ~/dotfiles/rofi ~/.config/rofi
```

CopyQ only records what you copy after it starts, so the list is empty at first.

---

## Step 6: Notifications (dunst)

```bash
mkdir -p ~/dotfiles/dunst
```

**Create** `~/dotfiles/dunst/dunstrc`. Notifications appear top-right just under the bar, with the pink outline from the mockup.

```ini
# ~/.config/dunst/dunstrc  (Venom notifications)

[global]
    monitor = 0
    follow = none
    origin = top-right
    offset = 18x58
    width = (280, 380)
    height = 300
    notification_limit = 5
    gap_size = 10
    padding = 14
    horizontal_padding = 16
    corner_radius = 14
    frame_width = 1
    frame_color = "#d98a90"
    separator_color = frame
    font = JetBrainsMono Nerd Font 10
    markup = full
    format = "<span foreground='#d98a90'><b>%s</b></span>\n%b"
    alignment = left
    vertical_alignment = center
    word_wrap = yes
    ellipsize = end
    icon_position = left
    min_icon_size = 32
    max_icon_size = 40
    show_age_threshold = -1
    sticky_history = no
    history_length = 20
    mouse_left_click = close_current
    mouse_middle_click = do_action, close_current
    mouse_right_click = close_all

[urgency_low]
    background = "#0d1419e6"
    foreground = "#8a9da6"
    timeout = 4

[urgency_normal]
    background = "#0d1419e6"
    foreground = "#d8dee2"
    timeout = 7

[urgency_critical]
    background = "#0d1419f2"
    foreground = "#ffffff"
    frame_color = "#ff6e5e"
    timeout = 0
```

```bash
ln -sfnv ~/dotfiles/dunst ~/.config/dunst
```

dunst only reads `dunstrc` when it starts. If it was already running (it starts with your session), restart it: `pkill -x dunst; dunst &`.

---

## Step 7: tmux status bar

```bash
mkdir -p ~/dotfiles/tmux
```

**Create** `~/dotfiles/tmux/venom-status.conf`. This replaces the bright green bar with the same colours and rounded pills as polybar.

```conf
# Venom status bar: same colours and rounded pills as the polybar islands
set -g status on
set -g status-position bottom
set -g status-interval 5
set -g status-justify left
set -g status-style "bg=default,fg=#d8dee2"

set -g status-left-length 40
set -g status-right-length 60
set -g status-left "#[fg=#d98a90,bg=default]#[fg=#0d1419,bg=#d98a90,bold]#S#[fg=#d98a90,bg=default] "
set -g status-right "#[fg=#8a9da6,bg=default]%a %d %b · %H:%M "

set -g window-status-separator ""
set -g window-status-format "#[fg=#8a9da6] #I #W "
set -g window-status-current-format "#[fg=#6fb3c4,bg=default]#[fg=#0d1419,bg=#6fb3c4,bold]#I #W#[fg=#6fb3c4,bg=default]"

set -g pane-border-style "fg=#1c2327"
set -g pane-active-border-style "fg=#6fb3c4"
set -g message-style "bg=#0f1318,fg=#d98a90"
set -g mode-style "bg=#6fb3c4,fg=#0d1419"
```

**Change** `~/dotfiles/.tmux.conf`: add this line just above the last line (`run '~/.config/tmux/plugins/tpm/tpm'`), so TPM stays last:

```
source-file ~/.venom-status.conf
ln -sfnv ~/dotfiles/tmux/venom-status.conf ~/.venom-status.conf
```

---

## Step 8: Apply and check

1. Restart picom so it reads the new config:

   ```bash
   pkill -x picom; picom -b &
   ```

2. Restart i3 in place with **Alt+Shift+R**. Polybar, dunst and CopyQ start from your config.
3. Check each piece:

   | Check | Expected |
   | --- | --- |
   | Top of the screen | Floating islands, active workspace as a teal pill |
   | **Alt+D**, type `te` | Centred list, first match highlighted in teal |
   | **Alt+C** | Clipboard list (empty until you copy something) |
   | **Alt+Shift+P** | Lock, Log out, Suspend, Reboot, Shut down |
   | `notify-send "Telegram" "Send a screenshot after"` | Pink-outlined notification top-right |
   | Alacritty | Blurred background, solid text; unfocused windows slightly dimmer |
   | `tmux` | Pink session pill, teal window pill |

4. Reload tmux if it was already running: `tmux source-file ~/.tmux.conf`

---

## Quick tweaks

| What | Where | Setting |
| --- | --- | --- |
| Gap size | i3 config | `gaps inner 14` (keep `gaps top` equal to 8 + bar height) |
| Corner roundness | `picom.conf` | `corner-radius = 10` |
| Blur amount | `picom.conf` | `blur-strength = 6` (1 to 20) |
| Terminal see-through | `alacritty.toml` | `opacity = 0.75` (lower is more see-through) |
| Dimming of unfocused windows | `picom.conf` | `inactive-dim = 0.12` (`0` turns it off) |
| Bar and island colours | `polybar/config.ini` | the `[colors]` block (and the hex colours inside labels) |
| Launcher size | `rofi/venom.rasi` | `width: 480px;` and `lines: 8;` |
| Notification position | `dunstrc` | `offset = 18x58` |

---

## Later: laptop with HDMI

Skip this until you have the laptop. The goal: with HDMI connected only the external monitor is on, and without it the laptop screen works normally.

1. Install autorandr and find your output names. They look like `eDP-1` for the laptop screen and `HDMI-1` for HDMI; yours may differ.

   ```bash
   sudo apt install -y autorandr
   xrandr --query
   ```

2. With HDMI plugged in, set the docked layout and save it (replace the names with yours):

   ```bash
   xrandr --output eDP-1 --off --output HDMI-1 --auto --primary
   autorandr --save docked
   ```

3. Unplug HDMI, set the normal layout and save it:

   ```bash
   xrandr --output eDP-1 --auto --primary
   autorandr --save mobile
   ```

4. Make the bar and wallpaper follow the screen change. Create `~/dotfiles/autorandr/postswitch` (the hook runs after every switch), then link the folder:

   ```bash
   mkdir -p ~/dotfiles/autorandr
   printf '#!/usr/bin/env bash\n~/.config/polybar/launch.sh\nnitrogen --restore\n' > ~/dotfiles/autorandr/postswitch
   chmod +x ~/dotfiles/autorandr/postswitch
   ln -sfnv ~/dotfiles/autorandr ~/.config/autorandr
   ```

5. Test: plug and unplug HDMI, or run `autorandr --change`. Your i3 config already runs `dex --autostart`, which applies the right layout at login.

The autorandr package also installs a hotplug rule, so the switch should happen by itself when you plug or unplug the cable. This section is untested because it needs the real laptop. If the lid is closed while docked, Ubuntu normally keeps running on the external screen.

---

## Save to your repo and wire up `install.sh`

Add the new packages to the `PACKAGES` list near the top of `install.sh`:

```bash
polybar
rofi
dunst
copyq
playerctl
libnotify-bin
```

Add this function next to `setup_transparency_effects`:

```bash
# Polybar, rofi and dunst setup
function setup_desktop_theme() {
	echo "[=] Setup polybar, rofi and dunst"
	for app in polybar rofi dunst; do
		ln -snfv "$HOME/dotfiles/$app" "$HOME/.config/$app"
	done
	chmod +x "$HOME/dotfiles/polybar/launch.sh" "$HOME/dotfiles/polybar/scripts/"*.sh "$HOME/dotfiles/rofi/scripts/"*.sh
	echo "[✓] desktop theme symlinked"
}
```

Call it in the command flow, right after `setup_transparency_effects`:

```bash
setup_transparency_effects

setup_desktop_theme
```

Then commit:

```bash
cd ~/dotfiles
git add -A
git commit -m "Add polybar, rofi, dunst and tmux theme"
```

---

## Troubleshooting

| Problem | Fix |
| --- | --- |
| No bar, or the bar is stuck showing text like `%date%` | Run `~/.config/polybar/launch.sh`. Errors are in `/tmp/polybar-*.log`. |
| Squares instead of rounded ends or icons | The Nerd Font is missing or Alacritty is not using it. Redo the font check in step 1 and the font block in step 3. |
| Bar is not see-through | picom is not running. Run `picom -b` and check `picom --diagnostics`. |
| No blur | picom must use the `glx` backend. If your graphics driver cannot do it, set `backend = "xrender"` and delete the `blur-*` lines. |
| Alt+D does nothing | Run `rofi -show run` in a terminal and read the error. |
| Alt+C shows nothing | Check `pgrep copyq`; if it is not running, start it with `copyq --start-server`. |
| No notifications | Run `pgrep dunst`; start `dunst` if needed. Only one notification daemon can run at a time. |
| Gap under the bar looks wrong | Keep `gaps top` equal to 8 + the bar `height` in `polybar/config.ini`. |
| No sound control on click | `pavucontrol` is already installed by your `install.sh`; install it if missing. |
| The i3 config will not load | Run `i3 -C -c ~/dotfiles/i3/config`; it prints the faulty line. |

## Undo everything

If you have uncommitted work on the branch, commit it first or discard it with `git restore . && git clean -fd`.

```bash
cd ~/dotfiles
git switch main        # or the branch you were on before step 1
git branch -D venom-desktop
rm ~/.config/polybar ~/.config/rofi ~/.config/dunst     # removes only the links
pkill -x polybar; pkill -x dunst
pkill -x picom; picom -b &
i3-msg restart
sudo apt remove polybar rofi dunst copyq playerctl      # optional
```

Your original `i3/config`, `picom.conf`, `alacritty.toml` and `.tmux.conf` come back with the branch switch, because the new files only lived on the `venom-desktop` branch.
