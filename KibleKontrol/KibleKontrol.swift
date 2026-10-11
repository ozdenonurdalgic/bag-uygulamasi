import AppIntents
import SwiftUI
import WidgetKit

/// Kontrol Merkezi ve kilit ekranı düğmesi. Widget pusulaya erişemediği için canlı ok
/// gösteremez; dokununca Bağ'da tam ekran kıble pusulası açılır (eylem: Ortak/KibleyiAc.swift).
@main
struct KibleKontrolPaketi: WidgetBundle {
    var body: some Widget {
        KibleKontrol()
        KibleKisayolu()
    }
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

/// Ana ekran ve kilit ekranı kısayolu: dokununca `bag://kible` ile tam ekran pusula açılır.
/// Widget pusulaya erişemediği için ok sabittir; canlı ok uygulamada.
struct KibleKisayolu: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "com.ozden.bag.kible.kisayol", provider: SabitZaman()) { _ in
            KisayolGorunum()
                .widgetURL(URL(string: "bag://kible"))
                .containerBackground(for: .widget) { Color(red: 0.118, green: 0.478, blue: 0.353) }
        }
        .configurationDisplayName("Kıble")
        .description("Dokununca kıble pusulasını açar.")
        .supportedFamilies([.systemSmall, .accessoryCircular])
    }
}

private struct KisayolGorunum: View {
    @Environment(\.widgetFamily) private var aile

    var body: some View {
        if aile == .accessoryCircular {
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "location.north.fill").font(.title2.weight(.semibold))
            }
        } else {
            VStack(spacing: 10) {
                Image(systemName: "location.north.circle.fill")
                    .font(.system(size: 56, weight: .semibold))
                Text("Kıble").font(.headline)
            }
            .foregroundStyle(.white)
        }
    }
}

private struct SabitZaman: TimelineProvider {
    func placeholder(in context: Context) -> SabitGiris { SabitGiris(date: .now) }
    func getSnapshot(in context: Context, completion: @escaping (SabitGiris) -> Void) {
        completion(SabitGiris(date: .now))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<SabitGiris>) -> Void) {
        completion(Timeline(entries: [SabitGiris(date: .now)], policy: .never))
    }
}

private struct SabitGiris: TimelineEntry { let date: Date }
