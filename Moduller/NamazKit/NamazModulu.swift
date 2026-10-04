import SwiftUI

/// Bağ'ın temel seviyesi: Namaz uygulamasının tamamı.
/// Ayarları ayrı dosyada (bag.namaz) tutulur ki diğer modüllerin "tema" gibi anahtarlarıyla karışmasın.
public struct NamazModulu: View {
    @State private var depo = DuaDepo()
    private let ileriAc: () -> Void

    private static let ayarlar = UserDefaults(suiteName: "bag.namaz")!
    private static let fontlar: Void = Fontlar.kaydet()

    public init(ileriAc: @escaping () -> Void) {
        _ = Self.fontlar
        self.ileriAc = ileriAc
    }

    public var body: some View {
        KokGorunum()
            .environment(depo)
            .environment(\.ileriSeviye, IleriSeviyeEylemi(ac: ileriAc))
            .defaultAppStorage(Self.ayarlar)
    }
}
