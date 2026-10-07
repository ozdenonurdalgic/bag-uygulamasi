import SwiftUI

/// Esma Hocası. Ayarları ve virdleri EsmaDepo.depo'da (Bağ'da bag.esma).
public struct EsmaModulu: View {
    public init() {}

    public var body: some View {
        EsmaAna().defaultAppStorage(EsmaDepo.depo)
    }
}
