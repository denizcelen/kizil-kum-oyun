#!/bin/bash
# Son commit'in Mac derlemesini bekler, çıktıyı $1 klasörüne indirir (gh gerekir; en çok ~50 sn, bitmediyse yeniden çalıştır).
R=repos/$(git remote get-url origin | sed -E 's#\.git$##; s#.*[/:]([^/]+/[^/]+)$#\1#'); S=$(git rev-parse HEAD); mkdir -p "$1"
for _ in $(seq 10); do D=$(gh api $R/commits/$S/check-runs --jq '.check_runs[0]|"\(.status) \(.conclusion)"'); [[ $D == completed* ]] && break; sleep 5; done
echo "$D"; [[ $D == completed* ]] || exit 2
rm -f "$1"/*; gh api $R/releases/tags/kizilkum-son --jq '.assets[]|"\(.id) \(.name)"' | while read -r i a; do gh api -H "Accept: application/octet-stream" $R/releases/assets/$i > "$1/$a" & done; sleep 6; head -40 "$1/gunluk.txt"
