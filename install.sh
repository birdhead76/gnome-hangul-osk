#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-or-later
# 지금 사용자에게만 설치한다. sudo로 실행하지 말 것.
set -e
cd "$(dirname "$0")"
U=hangul-osk@local
[ "$(id -u)" != 0 ] || [ -n "$ALLOW_ROOT" ] || { echo "sudo 없이 실행하세요."; exit 1; }
[ -f /usr/share/ibus/component/hangul.xml ] || { echo "먼저 설치하세요: sudo apt install ibus-hangul"; exit 1; }
case "$(gnome-shell --version 2>/dev/null)" in
"GNOME Shell 50"*) ;;
*) echo "GNOME 50에서만 시험했습니다. 지금: $(gnome-shell --version 2>/dev/null || echo 알 수 없음)"; exit 1 ;;
esac

S="${XDG_STATE_HOME:-$HOME/.local/state}/hangul-osk"
D="${XDG_DATA_HOME:-$HOME/.local/share}/gnome-shell/extensions/$U"
mkdir -p "$S" "$D"
# 처음 설치할 때의 설정만 저장해 uninstall.sh가 되돌린다.
[ -f "$S/sources" ] || gsettings get org.gnome.desktop.input-sources sources > "$S/sources"
[ -f "$S/initial-input-mode" ] || gsettings get org.freedesktop.ibus.engine.hangul initial-input-mode > "$S/initial-input-mode"
[ -f "$S/screen-keyboard" ] || gsettings get org.gnome.desktop.a11y.applications screen-keyboard-enabled > "$S/screen-keyboard"

cp "$U"/* "$D/"
# 새로 넣은 확장은 다시 로그인해야 보이므로 켤 목록에 직접 적는다.
python3 -I - "$U" <<'E'
import ast, subprocess, sys
key = ["org.gnome.shell", "enabled-extensions"]
now = subprocess.check_output(["gsettings", "get", *key], text=True).strip().removeprefix("@as ")
names = ast.literal_eval(now)
if sys.argv[1] not in names:
    subprocess.check_call(["gsettings", "set", *key, str(names + [sys.argv[1]])])
E
gsettings set org.freedesktop.ibus.engine.hangul initial-input-mode hangul
gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled true
gsettings set org.gnome.desktop.input-sources sources "[('ibus', 'hangul')]"
echo "설치했습니다. 로그아웃한 뒤 다시 로그인하세요. 그 전에는 지구본 키로 영어가 안 될 수 있습니다."
