# Bağ (iOS)

A single iOS app (SwiftUI, iOS 18+) that brings fourteen learning and practice modules under one roof: prayer guide, dhikr counter, Qur'an word-by-word meaning, two translations side by side, memorization, Arabic reading course, library, prophets timeline, night sky and more. Works fully offline.

## Engineering highlights
- **Modular architecture:** each app lives in its own repository and is compiled into Bağ as a framework (`NamazKit`, `ZikirKit`, `MealKit`, `EzberKit`, …) through one XcodeGen `project.yml`. The standalone apps still build on their own.
- **Clean module boundaries:** every module exposes a single public entry screen; resources load from the module's own bundle; settings live in per-module `UserDefaults` suites.
- **Two levels:** a simple mode that shows only the prayer guide, and an advanced mode with a side panel for every module. The app remembers the open module, tab and sub-screen.
- **Home-screen widget** for prayer times, shared with the app through an App Group.
- **Data migration script** that moves user data from the older standalone apps into Bağ.

**Tech:** Swift, SwiftUI, WidgetKit, App Groups, XcodeGen, shell and Python tooling.

---
*Türkçe açıklama aşağıda.*

# Bağ

Namaz, Zikir, Kelime Meal, Ezber ve Firâset uygulamalarının tek çatısı. Yalnız iOS (18+).

- **Temel seviye:** yalnız Namaz. Namaz → Ayarlar → "İleri seviyeyi aç".
- **İleri seviye:** Zikir · Meal · Mealler (Elmalılı + Öztürk) · Anlamıyla (namazda okunanlar) · Ezber · Esmâ · Okuma · Kitaplık · Peygamberler · Gökyüzü · Firâset · Tohum · Pomodoro tam ekran. Sağ kenardaki ince tutamağa dokun ya da sola çek: bölüm paneli açılır; en alttaki ↙ temel seviyeye döner.
- Namaz vakitleri: Namaz ekranının başındaki karttan şehir seçilir (Tuzla / Bartın); aynı şehir "Namaz vakitleri" widget'ında görünür (App Group `group.com.ozden.bag`).
- Seviye, bölüm, her modülün sekmesi ve açık alt ekranı kaydedilir; uygulama kaldığı yerden açılır.

## Yapı
Her uygulama kendi reposunda kalır; `project.yml` onların kaynağını framework olarak derler
(NamazKit, ZikirKit, MealKit, IkiMealKit, AnlamKit, EzberKit, EsmaKit, OkumaKit, GokyuzuKit, FirasetKit, KitaplikKit, PeygamberlerKit, TohumKit, PomodoroKit).
FirasetKit'in kaynağı `~/fikir-gelistirme/ios/Firaset`; dosyaları Bağ'da `Documents/firaset/`, Mac'le eşitleme oradaki `araclar/esitle.py`. Aynı adlı tipler (`Tema`, `Sure`, `Veri`…) modül sınırında ayrışır.
`Moduller/*/…Modulu.swift` her modülün tek açık (public) giriş ekranıdır.

Modül kodunda iki kural:
- Kaynak dosyaları `Bundle.main` ile değil modülün kendi sınıfının paketiyle yüklenir
  (`Bundle(for: ZikirDepo.self)` gibi), yoksa Bağ'ın içinde bulunamaz.
- Ayarlar Bağ'da modüle özel dosyadadır (`bag.namaz`, `bag.meal`, `bag.ikimeal`, `bag.ezber`…); `@AppStorage` bunu
  `.defaultAppStorage` ile kendiliğinden kullanır. `UserDefaults.standard`'a doğrudan yazılmaz.

## Derleme
`bash derle.sh` — xcodegen + derleme + "Akşam"a yükleme. Dört uygulama tek başına da derlenmeye devam eder.

## Eski uygulamalardan veri taşıma
Telefonun kilidi açıkken:
1. `bash arac/veri_tasi.sh al` — dört uygulamanın verisi `yedek/<tarih>/` altına (eski uygulamalara dokunmaz).
2. Telefonda yer aç (ücretsiz profil en fazla 3 uygulama), `bash derle.sh` ile Bağ'ı yükle.
3. `bash arac/veri_tasi.sh ver` — yedek Bağ'a yüklenir; Bağ'ı yeniden aç.
