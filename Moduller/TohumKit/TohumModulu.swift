import SwiftUI

/// Hâtır kaydı ve Yol (istişare notları). Kayıtlar Bağ'ın Documents/tohum klasöründe;
/// Mac'te tohum/arac/cek.sh ve gonder.sh bunu com.ozden.bag kabından okur/yazar.
public struct TohumModulu: View {
    @State private var acik = AcikAyet.ortak
    public init() {}

    public var body: some View {
        AnaEkran()
            .sheet(item: Binding(get: { acik.ayet.map(AyetKimlik.init) }, set: { acik.ayet = $0?.ayet })) {
                AyetSayfasi(ayet: $0.ayet)
            }
    }
}

/// Nefs âyeti bildirimleri. Bağ'ın bildirim temsilcisi "nefs-" önekli olanları buraya yollar.
public enum TohumBildirim {
    public static let onEk = Hatirlatici.onEk
    /// Dokunulan bildirim Bağ'da Tohum bölümünü açsın diye yayınlanır.
    public static let acilacak = Notification.Name("tohumNefsAyetiAcilacak")

    public static func doldur() { Task { await Hatirlatici.doldur() } }

    @MainActor public static func ac(kunye: String?) {
        AcikAyet.ortak.ayet = NefsAyetleri.liste.first { $0.kunye == kunye }
        NotificationCenter.default.post(name: acilacak, object: nil)
    }
}
