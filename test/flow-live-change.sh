#!/bin/bash
# 화면 없이 gnome-shell을 띄워 "한글 → 영어 선택 → 키보드 숨김 → 한글키" 순서를 시험한다.
T=/tmp/ok; rm -rf $T; mkdir -p $T/{c,k,s,r,d}; chmod 700 $T/r; export T
[ -z "$2" ] || { mkdir -p $T/d/gnome-shell/extensions; cp -r "$2" $T/d/gnome-shell/extensions/; }
cat > $T/e.js <<'E'
import Gtk from 'gi://Gtk?version=4.0'; import GLib from 'gi://GLib';
Gtk.init(); const w=new Gtk.Window({default_width:600,default_height:200}); const e=new Gtk.Entry(); w.set_child(e); w.present(); e.grab_focus();
GLib.timeout_add(0,200,()=>{try{const [,b]=GLib.file_get_contents(GLib.getenv('T')+'/purpose'); const n=new TextDecoder().decode(b).trim(); if(Gtk.InputPurpose[n]!==e.input_purpose)e.input_purpose=Gtk.InputPurpose[n];}catch(x){} return true});
e.connect('changed',()=>GLib.file_set_contents(GLib.getenv('T')+'/text',e.text)); new GLib.MainLoop(null,false).run();
E
cat > $T/in.sh <<'E'
gsettings set org.gnome.shell welcome-dialog-last-shown-version 99; [ "$1" = on ] && gsettings set org.gnome.shell enabled-extensions "['hangul-osk@local']"
gsettings set org.gnome.desktop.input-sources sources "[('ibus','hangul'),('xkb','us')]"
gsettings set org.freedesktop.ibus.engine.hangul initial-input-mode hangul
gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled true
timeout -k 2 150 gnome-shell --unsafe-mode --headless --no-x11 --virtual-monitor 1472x920 --wayland-display ok-0 > $T/log 2>&1 &
ev(){ gdbus call --session -d org.gnome.Shell -o /org/gnome/Shell -m org.gnome.Shell.Eval "$1" 2>&1; }
for i in $(seq 20); do sleep 1.5; ev 1 | grep -q true && break; done; sleep 5
ev 'Main.overview.hide()' >/dev/null; WAYLAND_DISPLAY=ok-0 gjs -m $T/e.js 2>$T/elog & sleep 5
ev 'Main.keyboard.open(0)' >/dev/null; sleep 2
M='const k=Main.keyboard._keyboard; const m=k._keyboardController._inputSourceManager;'
S="(()=>{$M"' const s=m.currentSource; let t=[]; const f=a=>{const x=a.label??a.text; if(typeof x=="string"&&x&&a.mapped)t.push(x); a.get_children().forEach(f)}; f(k); let im="noprops"; if(s.properties){im="none";let p; for(let i=0;(p=s.properties.get(i));++i) if(p.get_key()=="InputMode") im=p.get_state()} return [s.id,"mode="+im,"mru="+m._mruSources.map(x=>x.id),"osk="+k._keyboardVisible,"keys="+t.slice(0,10).join("")].join(" ")})()'
st(){ echo "$1 -> $(ev "$S")"; }
sw(){ ev "(()=>{$M m.inputSources[$1].activate(true)})()" >/dev/null; sleep ${2:-1.5}; }
key(){ ev "(()=>{const c=Main.keyboard._keyboard._keyboardController; c.keyvalPress($1); c.keyvalRelease($1)})()" >/dev/null; sleep .35; }
rk(){ key 0x72; key 0x6b; key 0x20; echo "   text: [$(cat $T/text)]"; }
ss(){ ev "(()=>{$M m._switchInputSource(global.display,null,null,{is_reversed:()=>false,get_name:()=>'switch-input-source',get_mask:()=>64})})()" >/dev/null; sleep 1.5; }
menu(){ ev "(()=>{$M k._popupLanguageMenu(k); const r=k._languagePopup._getMenuItems().slice(0,2).map(i=>i.label.text+':'+i._ornament).join(' | '); k._languagePopup.close(false); return r})()"; }
hide(){ ev 'Main.keyboard.close()' >/dev/null; sleep 1; }
show(){ ev 'Main.keyboard.open(0)' >/dev/null; sleep 1; }

# 실제 지구본 키 버튼을 찾아 누른다
tap(){ ev "(()=>{$M let n=0; const f=a=>{ if(a.keyButton&&a.mapped&&a._icon?.icon_name?.includes('layout')||a.keyButton?.child?.icon_name?.includes('layout')&&a.mapped){ if(!n++) a.emit('released'); } a.get_children().forEach(f)}; f(k); return 'keys='+n+' popup='+!!(k._languagePopup?.isOpen)})()"; sleep 1.2; }
SRC(){ gsettings set org.gnome.desktop.input-sources sources "$1"; sleep 3; show; }
st "login (hangul+us)"; rk
SRC "[('ibus','hangul')]"; st "live change to hangul only"; rk
echo "tap $(tap)"; st "globe 1"; ev "(()=>{$M k._languagePopup?.close(false)})()" >/dev/null; rk
echo "tap $(tap)"; st "globe 2"; ev "(()=>{$M k._languagePopup?.close(false)})()" >/dev/null; rk
echo "== us 거쳐 되돌리기"; SRC "[('xkb','us')]"; st "us only"; SRC "[('ibus','hangul')]"; st "back to hangul only"; rk
echo "tap $(tap)"; st "globe 3"; rk
echo "tap $(tap)"; st "globe 4"; rk
E
env -u DISPLAY -u WAYLAND_DISPLAY -u DBUS_SESSION_BUS_ADDRESS XDG_CONFIG_HOME=$T/c XDG_DATA_HOME=$T/d XDG_STATE_HOME=$T/s XDG_CACHE_HOME=$T/k XDG_RUNTIME_DIR=$T/r GSETTINGS_BACKEND=keyfile LIBGL_ALWAYS_SOFTWARE=1 timeout -k 3 170 dbus-run-session -- bash $T/in.sh $1 2>&1 | grep -vE 'dbus-daemon|portal|^$'
echo LOG; grep -E 'JS ERROR|TypeError|Exception|hangul-osk' $T/log | head; [ -n "$V" ] && tail -20 $T/log; tail -3 $T/elog
rm -rf $T
