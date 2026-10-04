import SwiftUI
import NamazKit
import ZikirKit
import MealKit
import EzberKit

@main
struct BagApp: App {
    var body: some Scene {
        WindowGroup { BagKok() }
    }
}

/// Maneviyat seviyesi. Temelde yalnız Namaz, ileride Zikir, Meal ve Ezber.
enum Seviye: String {
    case temel, ileri
}

/// İleri seviyenin bölümleri.
enum Bolum: String, CaseIterable, Identifiable {
    case zikir, meal, ezber
    var id: String { rawValue }

    var ad: String {
        switch self {
        case .zikir: "Zikir"
        case .meal: "Meal"
        case .ezber: "Ezber"
        }
    }

    var simge: String {
        switch self {
        case .zikir: "circle.circle"
        case .meal: "book"
        case .ezber: "brain.head.profile"
        }
    }
}

/// Seviye ve bölüm her değişimde kaydedilir; uygulama hep kaldığı yerden açılır.
struct BagKok: View {
    @AppStorage("bag.seviye") private var seviye = Seviye.temel
    @AppStorage("bag.bolum") private var bolum = Bolum.zikir
    @State private var ileriSor = false

    var body: some View {
        Group {
            switch seviye {
            case .temel:
                NamazModulu(ileriAc: { ileriSor = true })
            case .ileri:
                IleriSeviye(bolum: $bolum) { gec(.temel) }
            }
        }
        .sheet(isPresented: $ileriSor) {
            IleriSeviyeKarti { gec(.ileri) }
                .presentationDetents([.medium])
        }
    }

    private func gec(_ yeni: Seviye) {
        ileriSor = false
        withAnimation(.easeInOut(duration: 0.3)) { seviye = yeni }
    }
}

/// İleri seviye: üstte yalnız simgelerden oluşan ince bölüm şeridi, altında seçili bölümün kendi ekranları.
/// Şerit üstte durur ki bölümlerin kendi alt sekme çubuklarıyla üst üste binmesin.
private struct IleriSeviye: View {
    @Binding var bolum: Bolum
    let temeleDon: () -> Void
    @State private var temelSor = false

    var body: some View {
        Group {
            switch bolum {
            case .zikir: ZikirModulu()
            case .meal: MealModulu()
            case .ezber: EzberModulu()
            }
        }
        .id(bolum)
        .safeAreaInset(edge: .top, spacing: 0) { serit }
        .confirmationDialog("Temel seviyeye dönülsün mü?", isPresented: $temelSor, titleVisibility: .visible) {
            Button("Temel seviyeye dön", action: temeleDon)
        } message: {
            Text("Yalnız Namaz bölümü kalır. Zikir, meal ve ezber verilerin silinmez; ileri seviyeyi yeniden açınca yerinde durur.")
        }
    }

    private var serit: some View {
        HStack(spacing: 6) {
            ForEach(Bolum.allCases) { b in
                Button {
                    withAnimation(.snappy(duration: 0.25)) { bolum = b }
                } label: {
                    Image(systemName: b.simge)
                        .font(.body.weight(b == bolum ? .semibold : .regular))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .frame(maxWidth: .infinity)
                        .background {
                            if b == bolum { Capsule().fill(.tint.opacity(0.18)) }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .foregroundStyle(b == bolum ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                .accessibilityLabel(b.ad)
                .accessibilityAddTraits(b == bolum ? .isSelected : [])
            }
            Menu {
                Button("Temel seviyeye dön", systemImage: "arrow.down.backward.circle") { temelSor = true }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Seviye")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.bar)
        .sensoryFeedback(.selection, trigger: bolum)
    }
}

/// Temelden ileri seviyeye geçerken kısa açıklama.
private struct IleriSeviyeKarti: View {
    let gec: () -> Void
    @Environment(\.dismiss) private var kapat

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "arrow.up.forward.circle.fill")
                .font(.system(size: 44))
                .foregroundStyle(.tint)
            Text("İleri seviye").font(.title2.bold())
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Bolum.allCases) { b in
                    Label(b.ad, systemImage: b.simge)
                }
            }
            .font(.body)
            Text("Namaz bölümü temel seviyede kalır. İstediğin zaman geri dönebilirsin.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer(minLength: 0)
            Button(action: gec) {
                Text("İleri seviyeye geç").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            Button("Vazgeç") { kapat() }
        }
        .padding(24)
    }
}
