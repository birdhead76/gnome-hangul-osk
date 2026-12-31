#!/bin/sh
# 사용: ./run.sh flow-hangul-only.sh   (먼저 ./mk.sh)
# 보이지 않는 GNOME을 상자 안에서 띄워 키를 누르고, 단계마다 자판 그림과 입력된 글자를 적는다.
cd "$(dirname "$0")"
rm -rf x; mkdir x; cp -r ../hangul-osk@local x/; cp ../install.sh ../uninstall.sh x/; cp "$1" x/flow.sh; tar -cf x.tar --owner=0 --group=0 x
export MODE=on N=hangul-osk@local
cat x.tar box.tar | mmdebstrap --unshare-helper sh -euc '
cd /; R=/mnt; mount -t tmpfs -o size=8G,mode=755 t $R; tar -C $R --exclude=./dev/* -xif -
mount -t proc p $R/proc; mount --rbind /sys $R/sys; mount -t tmpfs t $R/run; mount -t tmpfs t $R/tmp; mkdir -p $R/dev/shm $R/dev/pts $R/run/dbus
for d in null zero urandom random; do rm -f $R/dev/$d; touch $R/dev/$d; mount --bind /dev/$d $R/dev/$d; done; chmod 1777 $R/dev/shm
chroot $R sh -c "export HOME=/root LANG=C.UTF-8 V=${V:-}; dbus-uuidgen --ensure; dbus-daemon --system --fork; python3 -m dbusmock --system --template logind >/dev/null 2>&1 & sleep 2; bash /x/flow.sh $MODE /x/$N"
' 2>&1