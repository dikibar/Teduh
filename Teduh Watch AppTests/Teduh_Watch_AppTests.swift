import Foundation
import Testing

/// Menjaga konfigurasi yang diwajibkan R1 dan R2.
struct KonfigurasiWatchTests {
    private let info = Bundle.main.infoDictionary ?? [:]

    @Test func berjalanTanpaAplikasiIPhone() {
        #expect(info["WKRunsIndependentlyOfCompanionApp"] as? Bool == true)
    }

    @Test func sesiMindfulnessAktif() {
        let mode = info["WKBackgroundModes"] as? [String] ?? []
        #expect(mode == ["mindfulness"])
    }
}
