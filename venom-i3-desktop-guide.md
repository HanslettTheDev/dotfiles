# Venom i3 desktop guide

Ubuntu 24.04 · i3 · polybar · rofi · picom · dunst · tmux

This guide sets up the Venom desktop from the files in this repo. The files themselves are the source of truth, so the guide points at them instead of pasting copies that could drift out of date.

**What you get**

- **Bar:** a compact floating bar made of rounded islands. Workspaces on the left (the active one is a teal pill), the current music track, the clock in the middle, then CPU, RAM and SSD/HDD, Ethernet, Wi-Fi, volume, system tray and a power button on the right. Each stat has an icon and a short label.
- **Windows:** 14 px gaps, slightly rounded corners, a 2 px teal border on the focused window, a blurred see-through terminal with solid text, and unfocused windows dimmed slightly.
- **Menus:** a centred command list on Alt+D, clipboard history on Alt+C, a power menu on Alt+Shift+P.
- **Extras:** styled notifications, a matching tmux status bar, and an i3 mode indicator (a pink pill with `resize`, `save` or `restore`).
- **Unchanged:** Alt as the mod key, your other shortcuts, screenshots, your Venom wallpaper and your lock screen.

## Where everything lives

| What | File in this repo | Linked to |
| --- | --- | --- |
| i3 | `i3/config`, `i3/monitors.sh` | `~/.config/i3` |
| Bar | `polybar/config.ini`, `polybar/launch.sh`, `polybar/scripts/music.sh`, `polybar/scripts/mode.sh` | `~/.config/polybar` |
| Compositor | `picom/picom.conf`, `picom/launch.sh` | `~/.config/picom` |
| Menus | `rofi/config.rasi`, `rofi/venom.rasi`, `rofi/scripts/clipboard.sh`, `rofi/scripts/powermenu.sh` | `~/.config/rofi` |
| Notifications | `dunst/dunstrc`, `dunst/launch.sh` | `~/.config/dunst` |
| Terminal | `alacritty/alacritty.toml` | `~/.config/alacritty` |
| tmux bar | `tmux/venom-status.conf` | `~/.venom-status.conf` |

`install.sh` does all of the linking and installing below. Follow the steps by hand if you prefer to see each change.

## Step 1: Install packages

Work on a branch so everything can be undone with one command.

```bash
cd ~/dotfiles
git switch -c venom-desktop

sudo apt update
sudo apt install -y polybar rofi dunst copyq playerctl libnotify-bin psmisc x11-xserver-utils
```

`psmisc` provides `killall` (used by the dunst launcher) and `x11-xserver-utils` provides `xrandr` (used by the monitor script).

Check that the Nerd Font is installed. The bar's icons and rounded ends come from it.

```bash
fc-list : family | grep -i "^JetBrainsMono Nerd Font"
```

If that prints nothing, run `bash ~/dotfiles/font_install.sh` and check again.

## Step 2: Link the configs

```bash
for app in i3 polybar picom rofi dunst alacritty; do
  ln -sfnv ~/dotfiles/$app ~/.config/$app
done
ln -sfnv ~/dotfiles/tmux/venom-status.conf ~/.venom-status.conf

chmod +x ~/dotfiles/polybar/launch.sh ~/dotfiles/polybar/scripts/*.sh \
         ~/dotfiles/rofi/scripts/*.sh ~/dotfiles/picom/launch.sh \
         ~/dotfiles/dunst/launch.sh ~/dotfiles/i3/monitors.sh
```

## Step 3: i3

`i3/config` already contains these changes. The Venom block sits under the picom line:

```
exec_always --no-startup-id ~/.config/picom/launch.sh
exec_always --no-startup-id ~/.config/polybar/launch.sh
exec_always --no-startup-id ~/.config/dunst/launch.sh
exec --no-startup-id copyq --start-server
exec_always --no-startup-id ~/.config/i3/monitors.sh

gaps inner 14
gaps outer 4
default_border pixel 2
default_floating_border pixel 2
hide_edge_borders none
for_window [class=".*"] border pixel 2

# class                 border   backgr.  text     indicator child_border
client.focused          #6fb3c4  #6fb3c4  #0d1419  #6fb3c4   #6fb3c4
client.focused_inactive #1c2327  #1c2327  #8a9da6  #1c2327   #1c2327
client.unfocused        #1c2327  #1c2327  #8a9da6  #1c2327   #1c2327
client.urgent           #d98a90  #d98a90  #0d1419  #d98a90   #d98a90
```

plus the two shortcuts `$mod+c` (clipboard) and `$mod+Shift+p` (power menu), and `$mod+d` now runs `rofi -show run`. The old `bar { status_command i3status }` block is removed.

- **Launcher scripts:** `picom/launch.sh`, `polybar/launch.sh` and `dunst/launch.sh` stop the running program, then start it again. Because they run with `exec_always`, every i3 restart (Alt+Shift+R) reloads their config, so you never have to kill a daemon by hand.
- **No `gaps top`:** polybar reserves its own space at the top of the screen (see below), so the windows sit 18 px under the bar (4 outer + 14 inner).
- **Border colours:** each column is set on purpose, because i3 uses different columns depending on how the border is drawn.

Check the file (no output means it is valid):

```bash
i3 -C -c ~/dotfiles/i3/config
```

## Step 4: Polybar

Always start the bar with `~/.config/polybar/launch.sh`, never with `polybar main` directly.

**Why:** the icons are private-use characters that get lost when text is copied around. `launch.sh` writes each one as a `\U` escape, then passes it to polybar through environment variables, and `config.ini` reads them as `${env:NAME}`. Polybar only expands `${env:...}` when it makes up the whole value of a setting, so any string that mixes icons and formatting (for example the active-workspace pill and the `CPU`/`RAM`/`SSD` prefixes) is built in `launch.sh` and handed over whole.

**Size:** the bar is 32 px tall, with a transparent 8 px border on top and 18 px on each side. That border makes the floating margins, and it is also what tells i3 how much room to leave. The text is 12 px. The rounded island ends are a 24 px font, roughly three quarters of the bar height, so they join the island bodies.

**What each island shows:**

- **Workspaces:** the active workspace is a teal pill with its number inside, drawn with the rounded-end glyphs, two solid blocks and the number printed on top (the `WS_FOCUSED` string in `launch.sh`). The others are plain numbers; urgent ones turn rose. Workspace 10 shows as `0`, matching Alt+0.
- **Mode pill:** while an i3 mode is active (Alt+R resize, Alt+B save, Alt+N restore) a pink pill with the mode name appears next to the workspaces. It disappears in the default mode. `scripts/mode.sh` prints it.
- **Music:** `scripts/music.sh` checks every player, shows the one that is playing (or paused), and prints nothing when there is none. Click to play or pause, right-click or scroll for next and previous.
- **Clock:** weekday, day, month and time.
- **System:** CPU load, RAM in use, and used disk space. The disk label is `SSD` or `HDD`, picked automatically by `launch.sh` (it falls back to `DISK` if it cannot tell). A battery island appears by itself on a laptop.
- **Network:** Ethernet and Wi-Fi (signal and IP). "off" states are dimmed.
- **Right end:** volume (the icon changes with the level, right-click opens `pavucontrol`), the system tray, and the power button.

The tray sits inside the right-hand island, so its icons share the island background.

## Step 5: Blur, rounded corners and dimming (picom, Alacritty)

`picom/picom.conf` gives windows a 10 px corner radius, soft shadows, a 12% dim on unfocused windows, short fades and blur behind see-through windows. It skips fullscreen windows (so a video is never dimmed or rounded), and skips blur for menus and tooltips.

The terminal is the only see-through window: `alacritty/alacritty.toml` sets `opacity = 0.75`, which picom blurs. Text stays solid, because only the background is transparent. Browser and Telegram stay opaque.

`alacritty.toml` also sets the JetBrainsMono Nerd Font, so tmux's rounded ends draw correctly.

## Step 6: Rofi

- **Alt+D:** `rofi -show run`, a centred command list with fuzzy matching and a teal highlight (`rofi/config.rasi`, `rofi/venom.rasi`).
- **Alt+C:** `rofi/scripts/clipboard.sh` lists your CopyQ history in the same style. Picking an entry puts it back on the clipboard; paste it with Ctrl+V (Ctrl+Shift+V in Alacritty). CopyQ only records what you copy after it starts, so the list is empty at first.
- **Alt+Shift+P and the bar's power button:** `rofi/scripts/powermenu.sh` offers Lock, Log out, Suspend, Reboot and Shut down. Log out, Reboot and Shut down ask for confirmation.

## Step 7: Notifications (dunst)

`dunst/dunstrc` puts notifications at the top right, under the bar, with a pink outline and rounded corners. Sender pictures (for example Telegram avatars) show on the left. Critical alerts get a red tint and stay until dismissed.

dunst only reads `dunstrc` when it starts. `dunst/launch.sh` restarts it on every i3 start; to apply a change without restarting i3, run `~/.config/dunst/launch.sh`.

## Step 8: tmux

`tmux/venom-status.conf` restyles the status bar with the same colours and rounded pills: a pink session pill, the active window as a teal pill, dim inactive windows and the date on the right. `.tmux.conf` loads it with `source-file ~/.venom-status.conf`, placed above the `run ... tpm` line so TPM stays last.

Reload a running tmux with `tmux source-file ~/.tmux.conf`.

## Step 9: Apply and check

Restart i3 in place with **Alt+Shift+R**, then check:

| Check | Expected |
| --- | --- |
| Top of the screen | Floating islands; the active workspace is a teal pill |
| Alt+R, Alt+B or Alt+N | A pink pill with the mode name; Escape removes it |
| Alt+D, type `te` | Centred list, first match highlighted in teal |
| Alt+C | Clipboard list |
| Alt+Shift+P | Lock, Log out, Suspend, Reboot, Shut down |
| `notify-send "Telegram" "Send a screenshot after"` | Pink-outlined notification top right |
| Focused window | 2 px teal border; others dark grey and slightly dimmer |
| Alacritty | Blurred background, solid text |
| `tmux` | Pink session pill, teal window pill |

## Quick tweaks

| What | Where | Setting |
| --- | --- | --- |
| Bar height | `polybar/config.ini` | `height = 32` (then set the island-end font to about 3/4 of it) |
| Bar text size | `polybar/config.ini` | `pixelsize=12` on `font-0` and `font-1` |
| Gap under the bar | `polybar/config.ini` | `border-top-size = 8` |
| Island ends | `polybar/config.ini` | `font-4 ... pixelsize=24` |
| Active-workspace pill size | `polybar/config.ini` | `font-3 ... pixelsize=16` (the offsets in `WS_FOCUSED` in `launch.sh` were tuned for it) |
| Window gaps | `i3/config` | `gaps inner 14`, `gaps outer 4` |
| Border colour or thickness | `i3/config` | the `client.*` lines and `border pixel 2` |
| Corner roundness | `picom/picom.conf` | `corner-radius = 10` |
| Blur amount | `picom/picom.conf` | `blur-strength = 6` |
| Dimming | `picom/picom.conf` | `inactive-dim = 0.12` (`0` turns it off) |
| Terminal see-through | `alacritty/alacritty.toml` | `opacity = 0.75` |
| Launcher size | `rofi/venom.rasi` | `width` and `lines` |
| Notification position | `dunst/dunstrc` | `offset = 18x58` (keep it just under the bar) |

After changing polybar, run `~/.config/polybar/launch.sh`. After changing picom, run `~/.config/picom/launch.sh`.

## Laptop with HDMI

`i3/monitors.sh` handles this by itself. It watches the video outputs: while HDMI is connected it turns the laptop screen off and makes HDMI the primary display, and when you unplug it the laptop screen comes back. After each change it restores the wallpaper and restarts the bar. On a desktop with no built-in screen it does nothing.

It looks for outputs named `eDP...` or `LVDS...` (laptop screen) and `HDMI...`. If your laptop names them differently, check with `xrandr --query` and edit the two patterns at the top of `apply()`. This has not been tested on real laptop hardware, so check the first plug and unplug.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| No bar, or odd text like `${env:...}` in it | Start it with `~/.config/polybar/launch.sh`; errors are in `/tmp/polybar.log`. |
| Squares instead of icons or rounded ends | The Nerd Font is missing or not installed for your user. Redo the font check in step 1. |
| Notifications look like the default style | dunst started before the config existed. Run `~/.config/dunst/launch.sh`. |
| No blur | picom must use the `glx` backend. If your driver cannot do it, set `backend = "xrender"` and delete the `blur-*` lines. |
| Alt+D does nothing | Run `rofi -show run` in a terminal and read the error. |
| Alt+C shows nothing | Check `pgrep copyq`; start it with `copyq --start-server`. |
| Mode pill never appears | Check `pgrep -af mode.sh`, and that `i3-msg -t subscribe -m '["mode"]'` prints events when you press Alt+R. |
| Focused border is missing | Check `i3/config` still has `border pixel 2` (a leftover `border pixel 0` hides it). |
| Windows too close to or far from the bar | Keep `border-top-size + height` in `polybar/config.ini` in sync with the dunst offset. |
| The i3 config will not load | Run `i3 -C -c ~/dotfiles/i3/config`; it prints the faulty line. |

## Undo everything

If you have uncommitted work on the branch, commit it first.

```bash
cd ~/dotfiles
git switch main        # or the branch you were on before step 1
rm ~/.config/polybar ~/.config/rofi ~/.config/dunst ~/.venom-status.conf     # removes only the links
killall polybar dunst picom
picom -b &
i3-msg restart
sudo apt remove polybar rofi dunst copyq playerctl      # optional
```

Your original `i3/config`, `picom.conf`, `alacritty.toml` and `.tmux.conf` come back with the branch switch, because the new files only live on the `venom-desktop` branch.
