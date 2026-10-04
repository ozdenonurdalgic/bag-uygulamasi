import SwiftUI

/// Zikir (Tesbih) uygulamasının tamamı. Bütün verisi Application Support/ZikirVerisi.json'da.
public struct ZikirModulu: View {
    @StateObject private var depo = ZikirDepo()

    public init() {}

    public var body: some View {
        KokGorunum().environmentObject(depo)
    }
}
