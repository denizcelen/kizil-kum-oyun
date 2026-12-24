BEKLE=9 cek 00-ilk-acilis; BEKLE=9 cek 0a-ilk-oyun -kosu 0 -bot; BEKLE=6 cek 0b-bos-hangar -sayfa hangar
BEKLE=9 cek 01-ana -zengin
cek 02-sefer -zengin -sayfa sefer; cek 03-hangar -zengin -sayfa hangar; cek 04-atolye -zengin -sayfa atolye; cek 05-gorevler -zengin -sayfa gorevler; cek 06-defter -zengin -sayfa defter; cek 07-ayarlar -zengin -sayfa ayarlar
BEKLE=16 cek 10-kumul -zengin -kosu 0 -dalga 2 -bot -fps -silahlar gunes:4,fuze:3
BEKLE=28 cek 11-kanyon-sonu -zengin -kosu 1 -dalga 8 -bot -fps -silahlar gunes:6,hilal:4,simsek:4
BEKLE=16 cek 12-harabe -zengin -kosu 4 -dalga 5 -bot -fps -silahlar serap:7,testere:6,cam:5,ayaz:5
BEKLE=16 cek 13-firtina -zengin -kosu 8 -dalga 8 -bot -fps -silahlar gunes:10,alev:10,hortum:10,fuze:10,simsek:10
BEKLE=9 cek 14-vaha -zengin -kosu 2 -dalga 4 -bot -silahlar gunes:2
BEKLE=9 cek 15-kemik-dev -zengin -kosu 3 -dalga 8 -bot -silahlar cam:4,gunes:3
BEKLE=9 cek 16-gece -zengin -kosu 6 -dalga 5 -bot -silahlar ayaz:4
BEKLE=9 cek 17-cam-dev -zengin -kosu 7 -dalga 8 -bot -silahlar hilal:5,simsek:4
BEKLE=9 cek 18-kanyon -zengin -kosu 1 -dalga 4 -bot -silahlar sacma:3
BEKLE=7 cek 19-kanyon-dev -zengin -kosu 1 -dalga 8 -bot -silahlar gunes:3
BEKLE=7 cek 1a-tanri -zengin -kosu 8 -dalga 8 -bot -silahlar mizrak:4
BEKLE=9 cek 1b-tilki -zengin -kosu 0 -dalga 1 -bot -silahlar gunes:1; BEKLE=9 cek 1c-col-alevi -zengin -kosu 1 -dalga 3 -bot -fps -silahlar alev:10
# Düşman mermileri: zayıf silahla ekranda biriksinler
BEKLE=15 cek 1d-mermi-tanri -zengin -kosu 8 -dalga 8 -bot -fps -silahlar gunes:1; BEKLE=12 cek 1e-mermi-harabe -zengin -kosu 4 -dalga 3 -bot -fps -silahlar gunes:1
# Vuruş hissi ve saldırı işaretleri tek karede görünmez: kısa film. film <ad> <sn> <bekle> <argümanlar>
film() { xcrun simctl terminate "$SIM" $B 2>/dev/null; xcrun simctl launch "$SIM" $B "${@:4}" > /dev/null; sleep "$3"; xcrun simctl io "$SIM" recordVideo --codec h264 --force "cikti/$1.mp4" > /dev/null 2>&1 & local f=$!; sleep "$(($2 + $3))"; pkill -INT -f "recordVideo.*$1.mp4"; wait $f; }
film 60-vurus-kumul 9 4 -zengin -kosu 0 -dalga 7 -bot -fps -silahlar gunes:2
BEKLE=5 cek 20-kart -zengin -kosu 2 -pencere kart; BEKLE=6 cek 21-bolge -zengin -kosu 1 -pencere bolge; BEKLE=5 cek 22-duraklat -zengin -kosu 1 -pencere duraklat; BEKLE=7 cek 23-sonuc -zengin -kosu 1 -pencere sonuc
# Katman ve mühür: sefer (açık/kapalı), hangar, defter, görevler, ana, sonuç; dört iz ve altın işleme oyunda
cek 7b-katman-sahin -zengin -katman 10 -gemi sahin -sayfa hangar; cek 70-katman-sefer -zengin -katman 3 -sayfa sefer; cek 71-katman-kapali -zengin -katman -1 -sayfa sefer; cek 72-katman-hangar -zengin -katman 10 -iz cam -sayfa hangar; cek 73-katman-defter -zengin -katman 3 -sayfa defter -sekme 3; cek 74-katman-gorev -zengin -katman 3 -sayfa gorevler; BEKLE=5 cek 75-katman-ana -zengin -katman 10
BEKLE=11 cek 76-katman-sonuc -zengin -katman 1 -kosu 0 -pencere tamsefer
BEKLE=9 cek 77-iz-halka -zengin -katman 9 -iz halka -kosu 0 -dalga 2 -bot -fps; BEKLE=9 cek 78-iz-yildiz -zengin -katman 9 -iz yildiz -kosu 2 -dalga 2 -bot -fps; BEKLE=9 cek 79-iz-cam-altin -zengin -katman 10 -iz cam -kosu 5 -dalga 2 -bot -fps; BEKLE=9 cek 7a-iz-kor-altin -zengin -katman 10 -iz kor -kosu 6 -dalga 2 -bot -fps
BEKLE=11 cek 24-ust-uste-kart -zengin -kosu 0 -pencere ustuste
# Yarım koşu: oynarken öldür, ana sayfada DEVAM ET, sonra sürdür
BEKLE=14 cek 40-sonsuz-kapanmadan -zengin -mod sonsuz -kosu 0 -dalga 3 -bot; BEKLE=4 cek 41-ana-devam -zengin -seciliMod sonsuz; BEKLE=3 cek 42-sonsuz-devam -zengin -devam -bot
# İlk dalgadan önce arkaya at, sonra öldür: açılışta kart ekranı gelmemeli (arkaya geçiş kaydı çalışmazsa gelir)
BEKLE=3 cek 43-arkaya-atmadan -zengin -kosu 1 -dalga 3 -pencere hemen; xcrun simctl launch "$SIM" com.apple.Preferences > /dev/null; sleep 3; BEKLE=3 cek 44-arkadan-devam -zengin -devam
# Çizim durmuşken arkaya at, geri dön: duraklat ekranı ve arkasındaki oyun görünmeli
BEKLE=6 cek 45-durmadan-once -zengin -kosu 1 -pencere duraklat; xcrun simctl launch "$SIM" com.apple.Preferences > /dev/null; sleep 3; xcrun simctl launch "$SIM" $B > /dev/null; sleep 3; xcrun simctl io "$SIM" screenshot cikti/46-arkadan-donus.png > /dev/null 2>&1
# Bölge geçişi ölçümü: önceden hazırlık kapalı (-eski) ve açık
olc() { local d f; d=$(xcrun simctl get_app_container "$SIM" $B data); f="$d/Documents/olcum.txt"; rm -f "$f"; BEKLE="${SN:-44}" cek "$1" -zengin -kosu 0 -bot -silahlar gunes:4,fuze:3 "${@:2}"; for _ in $(seq 15); do [ -s "$f" ] && break; sleep 1; done; cat "$f" || echo -n "ÖLÇÜM YOK"; echo; }
olc 50-olcum-once -olcum -eski; olc 51-olcum-sonra -olcum
SN=20 olc 52-sonsuz-muzik -olcum -mod sonsuz
cek 30-kayit-duruyor
