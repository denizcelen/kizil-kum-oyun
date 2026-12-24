#!/bin/bash
# Çizimi gör: arac/onizle.sh <çıktı.png> '<Swift ifadesi: [Resim] ya da Zemin>' <kaynak.swift...>   (T=0.3 zaman, ARKA=#c9a25f, OLCEK=2)
set -e; cd "$(dirname "$0")/.."; P=$(realpath -m "$1"); I="$2"; shift 2
G=/yapi/onizle-$$; mkdir -p /opt/sw$G; trap 'rm -rf /opt/sw'$G EXIT
python3 - "$I" "/opt/sw$G/main.swift" <<'P'
import sys; open(sys.argv[2],'w').write(open('arac/svg.swift').read()+open(__import__('os').environ.get('ANA','arac/onizle.swift')).read().replace('<<IFADE>>',sys.argv[1]))
P
arac/swiftc -Onone KizilKum/Cekirdek/{Temel,Cizim,Icerik}.swift "$@" $G/main.swift -o $G/a  > /opt/sw$G/hata 2>&1 || { grep -E "error" -A3 /opt/sw$G/hata | head -40; exit 1; }
chroot /opt/sw $G/a "${T:-0.3}" $G/a.html "${ARKA:-#c9a25f}" "${OLCEK:-2}"
NODE_PATH=$(npm root -g) node -e 'const{chromium}=require("playwright");(async()=>{const b=await chromium.launch(),p=await b.newPage();await p.goto("file://"+process.argv[1]);const s=await p.$("svg");await s.screenshot({path:process.argv[2]});await b.close()})()' /opt/sw$G/a.html "$P" && echo "OK $P"
