#!/bin/bash
# Oyunun bir karesi: arac/kare.sh <png> <bölge 0-8> <saniye> [dalga]
cd "$(dirname "$0")/.."; mkdir -p /opt/sw/yapi/kare; F=/yapi/kare/a
if [ ! -f /opt/sw$F ] || [ -n "$(find KizilKum/Cekirdek KizilKum/Resimler KizilKum/App/Deneme arac -newer /opt/sw$F -name '*.swift')" ]; then cat arac/svg.swift arac/kare.swift > /opt/sw/yapi/kare/main.swift
 arac/swiftc -O KizilKum/Cekirdek/*.swift KizilKum/Resimler/*.swift KizilKum/App/Deneme/Bot.swift /yapi/kare/main.swift -o $F 2>&1 | grep error: | head -20; fi
H=/yapi/kare/$$.html; chroot /opt/sw env KB=$2 KS=$3 KD=${4:-0} KT=${KT:-3} $F 0.3 $H x "${OLCEK:-1}"
NODE_PATH=$(npm root -g) node -e 'const{chromium}=require("playwright");(async()=>{const b=await chromium.launch(),p=await b.newPage({deviceScaleFactor:+process.argv[3]});await p.goto("file://"+process.argv[1]);await p.waitForFunction("document.title==\"ok\"");await (await p.$("#k")).screenshot({path:process.argv[2]});await b.close()})()' /opt/sw$H "$(realpath -m $1)" ${OLCEK:-1}; rm /opt/sw$H
