import SwiftUI

/// Elmalılı ve Öztürk meali alt alta. Ayarları ve okuma kayıtları Kayit.depo'da (Bağ'da bag.ikimeal).
public struct IkiMealModulu: View {
    @AppStorage("tema", store: Kayit.depo) private var tema: Tema = .sistem

    public init() {}

    public var body: some View {
        SurelerGorunum()
            .preferredColorScheme(tema.renkSemasi)
            .defaultAppStorage(Kayit.depo)
    }
}
