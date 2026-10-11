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

/// Widget'taki kısayolların hedefi. Simgeler Bağ'ın bölüm panelindekilerle aynı.
enum KisayolHedef: String, AppEnum, CaseIterable {
    case kible, namaz, zikir, meal, ezber, esma, okuma

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Bölüm"
    static var caseDisplayRepresentations: [KisayolHedef: DisplayRepresentation] = [
        .kible: "Kıble", .namaz: "Namaz", .zikir: "Zikir", .meal: "Meal",
        .ezber: "Ezber", .esma: "Esmâ", .okuma: "Okuma",
    ]

    var simge: String {
        switch self {
        case .kible: "location.north.fill"
        case .namaz: "figure.stand"
        case .zikir: "circle.circle"
        case .meal: "book"
        case .ezber: "brain.head.profile"
        case .esma: "sparkles"
        case .okuma: "character.book.closed"
        }
    }
}

/// Widget kısayolu: Bağ'ı açar ve istenen bölüme geçer (BagKok'un AppStorage anahtarları).
struct BagiAc: AppIntent {
    static var title: LocalizedStringResource = "Bağ'da aç"
    static var openAppWhenRun = true

    @Parameter(title: "Bölüm") var hedef: KisayolHedef

    init() {}
    init(_ hedef: KisayolHedef) { self.hedef = hedef }

    @MainActor
    func perform() async throws -> some IntentResult {
        #if BAG_UYGULAMA
        let d = UserDefaults.standard
        switch hedef {
        case .kible:
            KibleKatmani.tamEkranAc()
        case .namaz:
            KibleKatmani.tamEkranKapat()
            d.set("temel", forKey: "bag.seviye")
        default:
            KibleKatmani.tamEkranKapat()
            d.set("ileri", forKey: "bag.seviye")
            d.set(hedef.rawValue, forKey: "bag.bolum")
        }
        #endif
        return .result()
    }
}
