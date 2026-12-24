#!/bin/bash
# Botu derler: test/calistir.sh ; sonra: chroot /opt/sw /yapi/bot/a <kip> …
cd "$(dirname "$0")/.."; mkdir -p /opt/sw/yapi/bot; cp test/{main,sahte}.swift /opt/sw/yapi/bot/
nice -n 3 arac/swiftc -O -wmo KizilKum/Cekirdek/*.swift KizilKum/App/Deneme/Bot.swift /yapi/bot/sahte.swift /yapi/bot/main.swift -o /yapi/bot/a 2>&1 | grep error; ls -la /opt/sw/yapi/bot/a
