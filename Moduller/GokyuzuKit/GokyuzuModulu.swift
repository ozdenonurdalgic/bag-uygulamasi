import SwiftUI

/// Sakin gökyüzü gözlemi. Ayarlar Ayarlar.depo'da (Bağ'da bag.gokyuzu).
public struct GokyuzuModulu: View {
    public init() {}

    public var body: some View {
        GokyuzuAna().defaultAppStorage(Ayarlar.depo)
    }
}
