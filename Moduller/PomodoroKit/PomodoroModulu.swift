import SwiftUI

/// Pomodoro sayacı. Durum ve süreler bag.pomodoro'da; bitişte yerel bildirim.
public struct PomodoroModulu: View {
    public init() {}

    public var body: some View {
        PomodoroEkrani().defaultAppStorage(PomodoroSaat.depo)
    }
}
