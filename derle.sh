#!/bin/bash
# Derler, "Akşam"a (ya da CIHAZ=ad) yükler ve çalıştırır. Ekrana yalnız ilk hatayı basar.
set -o pipefail
cd "$(dirname "$0")"
CIHAZ="${CIHAZ:-Akşam}"
mkdir -p build
xcodegen -q
KIMLIK=$(xcrun devicectl list devices 2>/dev/null | awk -v a="$CIHAZ" '$1==a' | grep -oE '[0-9A-F]{8}-[0-9A-F]{16}' | head -1)
[ -z "$KIMLIK" ] && { echo "Cihaz bulunamadı: $CIHAZ"; exit 1; }
xcodebuild -project Bag.xcodeproj -scheme Bag -destination "id=$KIMLIK" -derivedDataPath build \
  -allowProvisioningUpdates build > build/son.log 2>&1 || { grep -m1 "error:" build/son.log || tail -5 build/son.log; exit 1; }
APP=build/Build/Products/Debug-iphoneos/Bag.app
xcrun devicectl device install app --device "$KIMLIK" "$APP" >/dev/null && \
xcrun devicectl device process launch --device "$KIMLIK" com.ozden.bag >/dev/null && echo "$CIHAZ cihazında çalışıyor."
