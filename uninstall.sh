#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-or-later
# 확장을 지우고 입력 설정을 설치 전으로 되돌린다.
set -e
U=hangul-osk@local
S="${XDG_STATE_HOME:-$HOME/.local/state}/hangul-osk"
D="${XDG_DATA_HOME:-$HOME/.local/share}/gnome-shell/extensions/$U"
[ -f "$S/sources" ] && gsettings set org.gnome.desktop.input-sources sources "$(cat "$S/sources")"
[ -f "$S/initial-input-mode" ] && gsettings set org.freedesktop.ibus.engine.hangul initial-input-mode "$(cat "$S/initial-input-mode")"
[ -f "$S/screen-keyboard" ] && gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled "$(cat "$S/screen-keyboard")"
python3 -I - "$U" <<'E'
import ast, subprocess, sys
key = ["org.gnome.shell", "enabled-extensions"]
now = subprocess.check_output(["gsettings", "get", *key], text=True).strip().removeprefix("@as ")
names = [n for n in ast.literal_eval(now) if n != sys.argv[1]]
subprocess.check_call(["gsettings", "set", *key, str(names)])
E
rm -rf "$D" "$S"
echo "되돌렸습니다. 로그아웃한 뒤 다시 로그인하세요."
