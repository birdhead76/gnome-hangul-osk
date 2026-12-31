#!/bin/sh
# 시험용 우분투 26.04 상자(box.tar, 약 1.1GB)를 만든다. x86-64 PC, mmdebstrap 필요
set -e
cd "$(dirname "$0")"
mmdebstrap --mode=unshare --arch=amd64 --variant=apt --format=tar --keyring=/usr/share/keyrings/ubuntu-archive-keyring.gpg \
 --components=main,universe --include=gnome-shell,gjs,gir1.2-gtk-4.0,ibus,ibus-hangul,ibus-gtk4,dbus-daemon,dbus-bin,libglib2.0-bin,libgl1-mesa-dri,procps,adwaita-icon-theme,gsettings-desktop-schemas,python3-dbusmock,gnome-settings-daemon-common \
 resolute box.tar "deb http://archive.ubuntu.com/ubuntu resolute main universe" "deb http://archive.ubuntu.com/ubuntu resolute-updates main universe" 2>&1 | tail -15
ls -la box.tar
