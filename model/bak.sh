#!/bin/bash
# bak.sh <betik> <ad...> : modelleri yan yana basar, /opt/b3d/c/bak.png
B=$1; shift; printf '%s\n' "$@" | xargs -P 4 -I{} sh -c "/opt/b3d/v/bin/python $B {} > /opt/b3d/{}.log 2>&1 || (echo HATA {}; grep -vE '^[0-9:.]+ ' /opt/b3d/{}.log | tail -5)"
/opt/b3d/v/bin/python - "$@" <<'P'
import sys; from PIL import Image
a=sys.argv[1:]; k=min(len(a),4); s=(len(a)+k-1)//k; w=1680//k if k>1 else 700; im=Image.new('RGB',(w*k,w*s),(120,72,44))
for i,x in enumerate(a): g=Image.open(f'/opt/b3d/c/{x}.png').resize((w,w),Image.LANCZOS); im.paste(g,(i%k*w,i//k*w),g)
im.save('/opt/b3d/c/bak.png')
P
