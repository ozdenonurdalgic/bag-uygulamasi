import SwiftUI

/// Kör hedef antrenmanı. Dosyalar Documents/firaset/, ayarlar bag.firaset (Depo.swift).
public struct FirasetModulu: View {
    public init() { Depo.kur() }

    public var body: some View {
        AnaEkran().defaultAppStorage(Depo.ayarlar)
    }
}
