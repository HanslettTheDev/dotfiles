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
