import SwiftUI
import WidgetKit

/// Namaz vakitleri: tarih, sıradaki vakte geri sayım, şehir ve günün altı vakti.
/// Şehir Bağ'da Namaz ekranındaki karttan seçilir (App Group: VakitAyari).
/// Dokununca Bağ kaldığı yerden açılır (widgetURL yok).
/// Geri sayım `Text(timerInterval:)` ile kendiliğinden işler; zaman çizelgesi yalnız vakit
/// geçişlerinde yeni giriş açar.
struct VakitWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "com.ozden.bag.vakit", provider: VakitSaglayici()) { g in
            VakitGorunum(giris: g)
                .containerBackground(for: .widget) { KibleKisayolu.yesil }
        }
        .configurationDisplayName("Namaz vakitleri")
        .description("Sıradaki vakte kalan süre ve günün vakitleri.")
        .supportedFamilies([.systemMedium, .accessoryRectangular])
    }
}

struct VakitGiris: TimelineEntry {
    let date: Date
    let sehir: Sehir
    let bugun: GunlukVakitler
    let simdiki: VakitAdi
    let sonraki: VakitAdi
    let sonrakiSaat: Date

    init(_ an: Date, _ sehir: Sehir) {
        let d = VakitHesabi.durum(an, sehir)
        date = an
        self.sehir = sehir
        bugun = d.bugun
        simdiki = d.simdiki
        sonraki = d.sonraki
        sonrakiSaat = d.sonrakiSaat
    }
}

struct VakitSaglayici: TimelineProvider {
    func placeholder(in context: Context) -> VakitGiris { VakitGiris(.now, .bartin) }
    func getSnapshot(in context: Context, completion: @escaping (VakitGiris) -> Void) {
        completion(VakitGiris(.now, VakitAyari.sehir))
    }

    /// Şimdi ve sonraki ~1,5 günün her vakit geçişi için bir giriş.
    func getTimeline(in context: Context, completion: @escaping (Timeline<VakitGiris>) -> Void) {
        let sehir = VakitAyari.sehir
        var girisler = [VakitGiris(.now, sehir)]
        var an = Date.now
        for _ in 0..<9 {
            an = VakitHesabi.durum(an, sehir).sonrakiSaat
            girisler.append(VakitGiris(an, sehir))
        }
        completion(Timeline(entries: girisler, policy: .atEnd))
    }
}

private struct VakitGorunum: View {
    let giris: VakitGiris
    @Environment(\.widgetFamily) private var aile

    private static let tarih: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "tr_TR")
        f.timeZone = VakitHesabi.saatDilimi
        f.dateFormat = "dd MMMM yyyy"
        return f
    }()
    private static let saat: DateFormatter = {
        let f = DateFormatter()
        f.timeZone = VakitHesabi.saatDilimi
        f.dateFormat = "HH:mm"
        return f
    }()

    var body: some View {
        switch aile {
        case .accessoryRectangular: kilitEkrani
        default: orta
        }
    }

    private var geriSayim: some View {
        Text(timerInterval: giris.date...giris.sonrakiSaat, countsDown: true)
            .monospacedDigit()
    }

    private var orta: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                VStack(spacing: 6) {
                    Text(Self.tarih.string(from: giris.date))
                        .font(.system(size: 15, weight: .medium))
                        .lineLimit(1).minimumScaleFactor(0.7)
                    geriSayim
                        .font(.system(size: 38, weight: .regular))
                        .multilineTextAlignment(.center)
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                        .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 4) {
                    Text(giris.sehir.ad.uppercased(with: Locale(identifier: "tr_TR")))
                        .font(.system(size: 15, weight: .semibold))
                    Text("\(giris.sonraki.ad) vaktine")
                        .font(.system(size: 15))
                    (Text(giris.sonrakiSaat, style: .relative) + Text(" kaldı"))
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.8))
                }
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 2) {
                ForEach(VakitAdi.allCases) { v in
                    let secili = v == giris.simdiki
                    VStack(spacing: 1) {
                        Text(v.ad).font(.system(size: 12, weight: secili ? .semibold : .regular))
                        Text(Self.saat.string(from: giris.bugun.saat(v)))
                            .font(.system(size: 13, weight: secili ? .semibold : .regular))
                            .monospacedDigit()
                    }
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 5)
                    .background(secili ? AnyShapeStyle(.white.opacity(0.22)) : AnyShapeStyle(.clear),
                                in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
        .foregroundStyle(.white)
    }

    private var kilitEkrani: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text("\(giris.sonraki.ad) \(Self.saat.string(from: giris.sonrakiSaat))")
                .font(.headline)
            geriSayim.font(.title2.weight(.semibold))
            Text(giris.sehir.ad).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
