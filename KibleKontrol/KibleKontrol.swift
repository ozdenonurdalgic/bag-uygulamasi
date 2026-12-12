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
        VakitWidget()
        if #available(iOS 26.0, *) { PomodoroCanli() }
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

/// Ana ekran: kıble ve bütün bölümlerin kısayolları. Kilit ekranı (yuvarlak): yalnız kıble.
/// Widget pusulaya erişemez; ok sabittir, canlı ok uygulamada açılır.
struct KibleKisayolu: Widget {
    static let yesil = Color(red: 0.118, green: 0.478, blue: 0.353)

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "com.ozden.bag.kible.kisayol", provider: SabitZaman()) { _ in
            KisayolGorunum()
                .widgetURL(URL(string: "bag://kible"))
                .containerBackground(for: .widget) { Self.yesil }
        }
        .configurationDisplayName("Bağ")
        .description("Kıble ve bölümlere tek dokunuşla.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
    }
}

private struct KisayolGorunum: View {
    @Environment(\.widgetFamily) private var aile
    private let bolumler: [KisayolHedef] = [.namaz, .zikir, .meal, .ezber, .esma, .okuma]

    var body: some View {
        switch aile {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "location.north.fill").font(.title2.weight(.semibold))
            }
        case .systemMedium:
            HStack(spacing: 12) {
                dugme(.kible, boy: 64).frame(maxWidth: .infinity, maxHeight: .infinity)
                izgara
            }
        default:
            VStack(spacing: 6) {
                dugme(.kible, boy: 30).frame(maxWidth: .infinity, maxHeight: .infinity)
                izgara
            }
        }
    }

    private var izgara: some View {
        Grid(horizontalSpacing: 6, verticalSpacing: 6) {
            ForEach(0..<2, id: \.self) { r in
                GridRow {
                    ForEach(bolumler[(r * 3)..<(r * 3 + 3)], id: \.self) { dugme($0, boy: 17) }
                }
            }
        }
    }

    private func dugme(_ h: KisayolHedef, boy: CGFloat) -> some View {
        Button(intent: BagiAc(h)) {
            Image(systemName: h.simge)
                .font(.system(size: boy, weight: .semibold))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.white.opacity(h == .kible ? 0 : 0.14), in: RoundedRectangle(cornerRadius: 12))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
        .accessibilityLabel(Text(KisayolHedef.caseDisplayRepresentations[h]?.title ?? ""))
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
