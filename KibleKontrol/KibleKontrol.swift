import AppIntents
import SwiftUI
import WidgetKit

/// Kontrol Merkezi ve kilit ekranı düğmesi. Widget pusulaya erişemediği için canlı ok
/// gösteremez; dokununca Bağ'da tam ekran kıble pusulası açılır (eylem: Ortak/KibleyiAc.swift).
@main
struct KibleKontrolPaketi: WidgetBundle {
    var body: some Widget { KibleKontrol() }
}

struct KibleKontrol: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "com.ozden.bag.kible") {
            ControlWidgetButton(action: KibleyiAc()) {
                Label("Kıble", systemImage: "location.north.circle.fill")
            }
        }
        .displayName("Kıble")
        .description("Kıble pusulasını açar.")
    }
}
