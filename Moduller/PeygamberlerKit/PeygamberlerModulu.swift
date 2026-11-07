import SwiftUI

/// Peygamberler ve kavimlerin zaman çizelgesi. Ayarlar PeygamberlerDepo.depo'da (bag.peygamberler).
public struct PeygamberlerModulu: View {
    public init() {}

    public var body: some View {
        Cizelge().defaultAppStorage(PeygamberlerDepo.depo)
    }
}
