#!/bin/bash
# Dört eski uygulamanın verisini telefondan Mac'e yedekler (al) ve Bağ'a yükler (ver).
#
#   bash arac/veri_tasi.sh al    # telefon → yedek/<tarih>/   (salt okuma, eski uygulamalara dokunmaz)
#   bash arac/veri_tasi.sh ver   # en son yedek → Bağ          (Bağ yüklü olmalı; önce kapatılır)
#
# Telefonun kilidi açık olmalı. Bağ'da her modülün ayar dosyası ayrıdır (bag.namaz, bag.meal,
# bag.ezber); eski uygulamaların ayar dosyaları bu adlarla yüklenir. Zikir'in ayarı yok, verisi tek JSON.
set -u
cd "$(dirname "$0")/.."
CIHAZ="${CIHAZ:-Akşam}"
KIMLIK=$(xcrun devicectl list devices 2>/dev/null | awk -v a="$CIHAZ" '$1==a' | grep -oE '[0-9A-F]{8}-[0-9A-F]{16}' | head -1)
[ -z "$KIMLIK" ] && { echo "Cihaz bulunamadı: $CIHAZ"; exit 1; }

# kaynak uygulama | kaynak yol | Bağ'daki yol
ESLER=(
  "com.ozden.zikir|Library/Application Support/ZikirVerisi.json|Library/Application Support/ZikirVerisi.json"
  "com.ozden.namaz|Documents/dualar.json|Documents/dualar.json"
  "com.ozden.namaz|Library/Preferences/com.ozden.namaz.plist|Library/Preferences/bag.namaz.plist"
  "com.ozden.kelimemeal|Library/Preferences/com.ozden.kelimemeal.plist|Library/Preferences/bag.meal.plist"
  "com.ozden.ezber|Documents/ezber.json|Documents/ezber.json"
  "com.ozden.ezber|Library/Preferences/com.ozden.ezber.plist|Library/Preferences/bag.ezber.plist"
  # Firâset'in dosyaları (hedefler, oturumlar…) bu betikle değil, ~/fikir-gelistirme/araclar/esitle.py ile gelir.
  "com.ozden.firaset|Library/Preferences/com.ozden.firaset.plist|Library/Preferences/bag.firaset.plist"
)

al() {
  local hedef="yedek/$(date +%Y-%m-%d_%H%M)"
  mkdir -p "$hedef"
  for es in "${ESLER[@]}"; do
    IFS='|' read -r uyg kaynak _ <<< "$es"
    mkdir -p "$hedef/$uyg/$(dirname "$kaynak")"
    if xcrun devicectl device copy from --device "$KIMLIK" --domain-type appDataContainer \
         --domain-identifier "$uyg" --source "$kaynak" --destination "$hedef/$uyg/$kaynak" >/dev/null 2>&1; then
      echo "alındı  $uyg  $kaynak"
    else
      echo "YOK     $uyg  $kaynak"
    fi
  done
  echo "Yedek: $hedef"
}

ver() {
  local yedek
  yedek=$(ls -d yedek/*/ 2>/dev/null | sort | tail -1)
  [ -z "$yedek" ] && { echo "Önce: bash arac/veri_tasi.sh al"; exit 1; }
  # Bağ açıkken yazılan ayar dosyasının üzerine iOS kendi bellekteki kopyasını yazabilir.
  xcrun devicectl device process terminate --device "$KIMLIK" --pid \
    "$(xcrun devicectl device info processes --device "$KIMLIK" 2>/dev/null | awk '/Bag.app/ {print $1; exit}')" >/dev/null 2>&1
  for es in "${ESLER[@]}"; do
    IFS='|' read -r uyg kaynak bagYolu <<< "$es"
    local dosya="$yedek$uyg/$kaynak"
    [ -f "$dosya" ] || { echo "atlandı $uyg  $kaynak (yedekte yok)"; continue; }
    if xcrun devicectl device copy to --device "$KIMLIK" --domain-type appDataContainer \
         --domain-identifier com.ozden.bag --source "$dosya" --destination "$bagYolu" >/dev/null 2>&1; then
      echo "yüklendi  $bagYolu"
    else
      echo "HATA      $bagYolu"
    fi
  done
}

case "${1:-}" in
  al) al ;;
  ver) ver ;;
  *) echo "Kullanım: bash arac/veri_tasi.sh al|ver"; exit 1 ;;
esac
