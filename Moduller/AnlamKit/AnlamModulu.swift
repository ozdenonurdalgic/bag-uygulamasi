import SwiftUI

/// Namazda okunanları anlamıyla öğrenme. İlerleme ve ayarlar Ilerleme.depo'da (Bağ'da bag.anlam).
public struct AnlamModulu: View {
    private static let fontlar: Void = Yazi.kaydet()

    public init() { _ = Self.fontlar }

    public var body: some View {
        AnlamAna().defaultAppStorage(Ilerleme.depo)
    }
}
