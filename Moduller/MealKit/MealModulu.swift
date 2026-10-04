import SwiftUI

/// Kelime kelime Kur'an meali. Ayarları ve okuma kayıtları Kayit.depo'da (Bağ'da bag.meal).
public struct MealModulu: View {
    @AppStorage("tema", store: Kayit.depo) private var tema: Tema = .sistem

    private static let fontlar: Void = ArapcaFont.kaydet()

    public init() { _ = Self.fontlar }

    public var body: some View {
        SurelerGorunum()
            .preferredColorScheme(tema.renkSemasi)
            .defaultAppStorage(Kayit.depo)
    }
}
