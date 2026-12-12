import SwiftUI
import AppIntents
import UserNotifications
import NamazKit
import ZikirKit
import MealKit
import EzberKit
import EsmaKit
import KitaplikKit
import PeygamberlerKit
import TecelliKit
import TekrarKit
import OkumaKit
import IkiMealKit
import AnlamKit
import GokyuzuKit
import FirasetKit
import TohumKit
import PomodoroKit

/// Pomodoro'nun Canlı Etkinlik / alarm düğmeleri Bağ'ın içinde çalışır.
struct BagEylemPaketi: AppIntentsPackage {
    static var includedPackages: [any AppIntentsPackage.Type] { [PomodoroEylemPaketi.self] }
}

@main
struct BagApp: App {
    @Environment(\.scenePhase) private var evre
    // Yalnız Mealler'in okuma ekranı yan döner.
    @UIApplicationDelegateAdaptor(YonTemsilcisi.self) private var temsilci

    init() {
        // Ayet bildirimine dokununca Meal'de o ayet açılır; ön plandayken de bildirim görünür.
        UNUserNotificationCenter.current().delegate = BildirimYonlendirici.ortak
    }

    var body: some Scene {
        WindowGroup {
            // Kıble oku her ekranın (tam ekran zen/metronom dahil) üstünde, ayrı pencerede.
            BagKok()
                .onAppear { KibleKatmani.kur() }
                .onOpenURL { u in if u.host == "kible" { KibleKatmani.tamEkranAc() } }
        }
            // Rastgele ayet bildirimi zinciri uygulama her öne geldiğinde tamamlanır.
            .onChange(of: evre) { _, yeni in if yeni == .active { AyetBildirimi.tazele(); TohumBildirim.doldur() } }
    }
}

/// Maneviyat seviyesi. Temelde yalnız Namaz, ileride Zikir, Meal, Ezber, Esmâ ve Okuma.
enum Seviye: String {
    case temel, ileri
}

/// İleri seviyenin bölümleri.
enum Bolum: String, CaseIterable, Identifiable {
    case zikir, meal, mealler, anlam, ezber, tekrar, esma, tecelli, okuma, kitaplik, peygamberler, gokyuzu, firaset, tohum, pomodoro
    var id: String { rawValue }

    var ad: String {
        switch self {
        case .zikir: "Zikir"
        case .meal: "Meal"
        case .mealler: "Mealler"
        case .anlam: "Anlamıyla"
        case .ezber: "Ezber"
        case .tekrar: "Tekrar"
        case .esma: "Esmâ"
        case .tecelli: "Tecelli"
        case .okuma: "Okuma"
        case .kitaplik: "Kitaplık"
        case .peygamberler: "Peygamberler"
        case .gokyuzu: "Gökyüzü"
        case .firaset: "Firâset"
        case .tohum: "Tohum"
        case .pomodoro: "Pomodoro"
        }
    }

    var simge: String {
        switch self {
        case .zikir: "circle.circle"
        case .meal: "book"
        case .mealler: "book.pages"
        case .anlam: "heart.text.square"
        case .ezber: "brain.head.profile"
        case .tekrar: "figure.walk"
        case .esma: "sparkles"
        case .tecelli: "moon.haze"
        case .okuma: "character.book.closed"
        case .kitaplik: "books.vertical"
        case .peygamberler: "hourglass"
        case .gokyuzu: "moon.stars"
        case .firaset: "eye"
        case .tohum: "leaf"
        case .pomodoro: "timer"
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
        .onReceive(NotificationCenter.default.publisher(for: AyetBildirimi.acilacak)) { _ in
            ileriSor = false
            withAnimation(.easeInOut(duration: 0.3)) {
                seviye = .ileri
                bolum = .meal
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: TohumBildirim.acilacak)) { _ in
            ileriSor = false
            withAnimation(.easeInOut(duration: 0.3)) {
                seviye = .ileri
                bolum = .tohum
            }
        }
        .sheet(isPresented: $ileriSor) {
            IleriSeviyeKarti { gec(.ileri) }
                .presentationDetents([.medium, .large])
        }
    }

    private func gec(_ yeni: Seviye) {
        ileriSor = false
        withAnimation(.easeInOut(duration: 0.3)) { seviye = yeni }
    }
}

/// İleri seviye: seçili bölüm tam ekran. Bölüm değiştirmek için sağ kenarda ince bir tutamak
/// var; dokununca ya da sola çekince Kontrol Merkezi gibi küçük bir panel açılır.
/// (Sağ üst köşeden aşağı çekme iOS'un kendi Kontrol Merkezi'ne ait, o yüzden kenar.)
private struct IleriSeviye: View {
    @Binding var bolum: Bolum
    let temeleDon: () -> Void
    @State private var panelAcik = false
    @State private var temelSor = false
    /// Kitaplık tam ekran okurken kenar tutamağı gizlenir.
    @State private var tutamakGizli = false

    /// Bağ'ın simgesindeki yeşil; modüllerin kendi vurgu renklerine karışmasın diye ayrı.
    private static let bagYesili = Color(red: 0.118, green: 0.478, blue: 0.353)

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .topTrailing) {
                Group {
                    switch bolum {
                    case .zikir: ZikirModulu()
                    case .meal: MealModulu()
                    case .mealler: IkiMealModulu()
                    case .anlam: AnlamModulu()
                    case .ezber: EzberModulu()
                    case .tekrar: TekrarModulu()
                    case .esma: EsmaModulu()
                    case .tecelli: TecelliModulu()
                    case .okuma: OkumaModulu()
                    case .kitaplik: KitaplikModulu()
                    case .peygamberler: PeygamberlerModulu()
                    case .gokyuzu: GokyuzuModulu()
                    case .firaset: FirasetModulu()
                    case .tohum: TohumModulu()
                    case .pomodoro: PomodoroModulu()
                    }
                }
                .id(bolum)

                if panelAcik {
                    Color.black.opacity(0.18)
                        .ignoresSafeArea()
                        .onTapGesture { kapat() }
                        .transition(.opacity)
                }

                Group {
                    if panelAcik {
                        panel(azamiYukseklik: g.size.height * 0.86).transition(.move(edge: .trailing).combined(with: .opacity))
                    } else if !tutamakGizli {
                        tutamak.transition(.opacity)
                    }
                }
                // Panel açıkken yukarıdan başlar; bölümler sığmazsa içinde kaydırılır.
                .padding(.top, g.size.height * (panelAcik ? 0.04 : 0.32))
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: KitaplikBildirim.tamEkran)) { n in
            withAnimation { tutamakGizli = (n.object as? Bool) ?? false }
        }
        .onChange(of: bolum) { _, _ in tutamakGizli = false }
        .sensoryFeedback(.selection, trigger: bolum)
        .sensoryFeedback(.impact(weight: .light), trigger: panelAcik)
        .confirmationDialog("Temel seviyeye dönülsün mü?", isPresented: $temelSor, titleVisibility: .visible) {
            Button("Temel seviyeye dön", action: temeleDon)
        } message: {
            Text("Yalnız Namaz bölümü kalır. Zikir, meal ve ezber verilerin silinmez; ileri seviyeyi yeniden açınca yerinde durur.")
        }
    }

    /// Kenardaki ince çizgi; dokunma alanı görünenden geniş.
    private var tutamak: some View {
        Capsule()
            .fill(.secondary.opacity(0.55))
            .frame(width: 5, height: 46)
            .padding(.leading, 18)
            .padding(.trailing, 3)
            .padding(.vertical, 16)
            .contentShape(Rectangle())
            .onTapGesture { ac() }
            .gesture(DragGesture(minimumDistance: 10).onEnded { d in
                if d.translation.width < -15 { ac() }
            })
            .accessibilityLabel("Bölümler")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { ac() }
    }

    private func panel(azamiYukseklik: CGFloat) -> some View {
        ScrollViewReader { kaydir in
        ScrollView(.vertical) {
        VStack(spacing: 12) {
            ForEach(Bolum.allCases) { b in
                Button {
                    bolum = b
                    kapat()
                } label: {
                    Image(systemName: b.simge)
                        .font(.title2.weight(.medium))
                        .frame(width: 58, height: 58)
                        .foregroundStyle(b == bolum ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
                        .background(Circle().fill(b == bolum ? AnyShapeStyle(Self.bagYesili) : AnyShapeStyle(.thinMaterial)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(b.ad)
                .accessibilityAddTraits(b == bolum ? .isSelected : [])
                .id(b)
            }
            Divider().frame(width: 40)
            Button {
                kapat()
                temelSor = true
            } label: {
                Image(systemName: "arrow.down.backward")
                    .font(.body.weight(.medium))
                    .frame(width: 44, height: 44)
                    .foregroundStyle(.secondary)
                    .background(Circle().fill(.thinMaterial))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Temel seviyeye dön")
        }
        .padding(12)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxHeight: azamiYukseklik)
        .fixedSize(horizontal: true, vertical: false)
        .onAppear { kaydir.scrollTo(bolum, anchor: .center) }
        }
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 16, y: 6)
        .padding(.trailing, 10)
        .simultaneousGesture(DragGesture(minimumDistance: 10).onEnded { d in
            if d.translation.width > 20 { kapat() }
        })
    }

    private func ac() { withAnimation(.spring(duration: 0.35)) { panelAcik = true } }
    private func kapat() { withAnimation(.spring(duration: 0.3)) { panelAcik = false } }
}

/// Temelden ileri seviyeye geçerken kısa açıklama.
private struct IleriSeviyeKarti: View {
    let gec: () -> Void
    @Environment(\.dismiss) private var kapat

    var body: some View {
        // Bölümler çoğaldıkça yarım ekrana sığmıyordu: liste kayar, düğmeler hep altta.
        VStack(spacing: 14) {
            ScrollView {
                VStack(spacing: 16) {
                    Image(systemName: "arrow.up.forward.circle.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.tint)
                    Text("İleri seviye").font(.title2.bold())
                    LazyVGrid(columns: [GridItem(.flexible(), alignment: .leading),
                                        GridItem(.flexible(), alignment: .leading)], spacing: 10) {
                        ForEach(Bolum.allCases) { b in
                            Label(b.ad, systemImage: b.simge).lineLimit(1)
                        }
                    }
                    .font(.body)
                    Text("Namaz bölümü temel seviyede kalır. İstediğin zaman geri dönebilirsin.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 10) {
                Button(action: gec) {
                    Text("İleri seviyeye geç").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                Button("Vazgeç") { kapat() }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }
}

/// Nefs âyeti bildirimleri (Tohum) kendi bölümüne, geri kalanı Meal'in temsilcisine gider.
final class BildirimYonlendirici: NSObject, UNUserNotificationCenterDelegate {
    static let ortak = BildirimYonlendirici()

    func userNotificationCenter(_ c: UNUserNotificationCenter, didReceive r: UNNotificationResponse,
                                withCompletionHandler tamam: @escaping () -> Void) {
        if r.notification.request.identifier.hasPrefix(TohumBildirim.onEk) {
            let kunye = r.notification.request.content.userInfo["kunye"] as? String
            DispatchQueue.main.async { TohumBildirim.ac(kunye: kunye) }
            tamam()
        } else {
            AyetBildirimi.temsilci.userNotificationCenter(c, didReceive: r, withCompletionHandler: tamam)
        }
    }

    func userNotificationCenter(_ c: UNUserNotificationCenter, willPresent n: UNNotification,
                                withCompletionHandler goster: @escaping (UNNotificationPresentationOptions) -> Void) {
        AyetBildirimi.temsilci.userNotificationCenter(c, willPresent: n, withCompletionHandler: goster)
    }
}
