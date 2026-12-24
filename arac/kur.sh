#!/bin/bash
# Yeni makinede oyunun araçlarını kurar; kuruluysa yalnız eksik bağları tamamlar (makine yeniden başlayınca bağlar düşer).
#   arac/kur.sh            Swift derleyicisi (/opt/sw, Ubuntu resolute): bot, kare.sh ve onizle.sh için
#   arac/kur.sh --model    ayrıca Blender (/opt/b3d/v, bpy): yalnız 3D görsel değişecekse
set -eo pipefail
K=${KOK:-/opt/sw}; R=$(cd "$(dirname "$0")" && git rev-parse --show-toplevel)
bagla() { mkdir -p "$K$2"; mountpoint -q "$K$2" || mount $1 "$2" "$K$2"; }
if [ ! -x "$K/usr/bin/swiftc" ]; then
  command -v debootstrap >/dev/null || { apt-get update -qq; apt-get install -y -qq debootstrap; } >/dev/null
  S=/usr/share/debootstrap/scripts; [ -e $S/resolute ] || ln -s gutsy $S/resolute
  debootstrap --variant=minbase --components=main,universe --include=ca-certificates resolute "$K" http://archive.ubuntu.com/ubuntu > /tmp/kur-sw.log 2>&1 || { tail -5 /tmp/kur-sw.log; exit 1; }
  bagla "-t proc" /proc; bagla --bind /dev
  chroot "$K" apt-get install -y --no-install-recommends swiftlang libstdc++-15-dev libc6-dev binutils >> /tmp/kur-sw.log 2>&1 || { tail -5 /tmp/kur-sw.log; exit 1; }
fi
bagla "-t proc" /proc; bagla --bind /dev; bagla --bind "$R"; mkdir -p "$K/yapi"
if [ "$1" = --model ] && [ ! -d /opt/b3d/v ]; then
  mkdir -p /opt/b3d/{on,son}; uv venv -q --python 3.13 /opt/b3d/v; uv pip install -q --python /opt/b3d/v/bin/python bpy==5.3.1 numpy pillow scikit-image scipy
fi
chroot "$K" swiftc --version 2>&1 | grep -m1 version
[ "$1" != --model ] || /opt/b3d/v/bin/python -c 'import bpy; print("Blender", bpy.app.version_string)' | tail -1
