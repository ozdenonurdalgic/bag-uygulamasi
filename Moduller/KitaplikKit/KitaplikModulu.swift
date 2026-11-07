import SwiftUI

/// Kitaplık (şimdilik Mesnevî). Ayarlar ve okuma yeri KitaplikDepo.depo'da (bag.kitaplik).
public struct KitaplikModulu: View {
    public init() {}

    public var body: some View {
        KitaplikAna().defaultAppStorage(KitaplikDepo.depo)
    }
}
