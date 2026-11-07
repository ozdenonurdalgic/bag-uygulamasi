import SwiftUI

/// Bir ismi kendinde tecelli ettirmek için rehber, isim kartları, oturum, istiğfar günlüğü ve yol.
/// Ayarlar ve kayıtlar TecelliDepo.depo'da (bag.tecelli).
public struct TecelliModulu: View {
    public init() {}

    public var body: some View {
        TecelliAna().defaultAppStorage(TecelliDepo.depo)
    }
}
