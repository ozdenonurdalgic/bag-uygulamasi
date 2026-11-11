import SwiftUI

/// Tekrar ile ezber: Husarî 2-3 kelime okur, sen tekrar edersin, telefon dinleyip ilerler. Ayarlar bag.tekrar'da.
public struct TekrarModulu: View {
    public init() {}

    public var body: some View {
        TekrarAna().defaultAppStorage(TekrarDepo.depo)
    }
}
