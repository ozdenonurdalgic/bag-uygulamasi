import SwiftUI

/// Ezber uygulamasının tamamı. İlerleme Documents/ezber.json'da, ayarlar bag.ezber'de.
public struct EzberModulu: View {
    @StateObject private var depo = EzberDepo()

    private static let ayarlar = UserDefaults(suiteName: "bag.ezber")!

    public init() {}

    public var body: some View {
        KokGorunum()
            .environmentObject(depo)
            .defaultAppStorage(Self.ayarlar)
    }
}
