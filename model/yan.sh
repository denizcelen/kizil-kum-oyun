#!/bin/bash
# yan.sh <çıktı.png> <ad…> : hızlı önizlemeleri tek resimde yan yana
C=$1; shift; /opt/b3d/v/bin/python - "$C" "$@" <<'P'
import sys; from PIL import Image
a=sys.argv[2:]; k=min(len(a),4); im=Image.new('RGB',(400*k,400*((len(a)+k-1)//k)))
for i,x in enumerate(a): im.paste(Image.open(f'/opt/b3d/on/{x}.png').resize((400,400)),(i%k*400,i//k*400))
im.save(sys.argv[1])
P
