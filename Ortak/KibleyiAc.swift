import AppIntents
#if BAG_UYGULAMA
import ZikirKit
#endif

/// Kontrol Merkezi / kilit ekranı düğmesinin eylemi. Hem uygulamada hem eklentide derlenir:
/// `openAppWhenRun` ile iOS önce Bağ'ı açar, `perform` Bağ'ın içinde çalışır.
/// (Eklentiden OpenURLIntent ile kendi uygulamasını açmak denendi, çalışmadı.)
struct KibleyiAc: AppIntent {
    static var title: LocalizedStringResource = "Kıbleyi aç"
    static var openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        #if BAG_UYGULAMA
        KibleKatmani.tamEkranAc()
        #endif
        return .result()
    }
}
