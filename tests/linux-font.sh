#!/bin/bash
# Exercise only the font sections with real fontconfig and no Steam or game install.
set -eu
HERE=$(cd "$(dirname "$0")/.." && pwd)
OS=Linux
testroot=$(mktemp -d)
trap 'rm -rf "$testroot"' EXIT
export HOME="$testroot/home" XDG_DATA_HOME="$testroot/data with spaces" XDG_CACHE_HOME="$testroot/cache"
export FONTCONFIG_FILE="$testroot/fonts.conf"
cat > "$FONTCONFIG_FILE" <<'XML'
<fontconfig>
  <dir prefix="xdg">fonts</dir>
  <cachedir prefix="xdg">fontconfig</cachedir>
</fontconfig>
XML
for script in install uninstall; do
  bash -n "$HERE/$script.sh"
  grep 'FONT_DIR=.*XDG_DATA_HOME' "$HERE/$script.sh" > "$testroot/$script.sh"
  echo 'test "$FONT_DIR" = "$XDG_DATA_HOME/fonts" || exit 1' >> "$testroot/$script.sh"
done
sed -n '/^FONT_SRC=/,/^fi$/p' "$HERE/install.sh" >> "$testroot/install.sh"
sed -n '/^FONT_PATH=/,/^fi$/p' "$HERE/uninstall.sh" >> "$testroot/uninstall.sh"
font="$XDG_DATA_HOME/fonts/NotoSansSC-Regular.otf"
source "$testroot/install.sh"
source "$testroot/install.sh"
cmp "$font" "$HERE/fonts/NotoSansSC-Regular.otf"
test "$(fc-match -f '%{file}' 'Noto Sans SC:lang=zh-cn')" = "$font"
fc-list -f '%{file}\n' ':lang=zh-cn' | grep -Fx "$font"
source "$testroot/uninstall.sh"
test ! -e "$font"
test -z "$(fc-list -f '%{file}' ':lang=zh-cn')"
printf original > "$font"
source "$testroot/install.sh"
source "$testroot/uninstall.sh"
test "$(cat "$font")" = original
rm "$font"
source "$testroot/install.sh"
printf replaced > "$font"
source "$testroot/uninstall.sh"
test "$(cat "$font")" = replaced
echo "fontconfig and ownership checks passed"
