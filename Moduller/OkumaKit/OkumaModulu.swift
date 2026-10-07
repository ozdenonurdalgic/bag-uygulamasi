import SwiftUI

/// Arapça okuma. İlerleme ve ayarlar Ilerleme.depo'da (Bağ'da bag.okuma).
public struct OkumaModulu: View {
    public init() {}

    public var body: some View {
        OkumaAna().defaultAppStorage(Ilerleme.depo)
    }
}
