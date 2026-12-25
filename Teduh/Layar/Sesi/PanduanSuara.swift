import AVFoundation
import SwiftUI

/// Membacakan arahan dengan suara bawaan perangkat. Mati sampai pengguna menyalakannya.
@MainActor
final class PanduanSuara {
    static let kunci = "panduanSuara"
    /// Terpisah dan menyala sejak awal: tanpa ini, pengguna VoiceOver tidak mendengar pergantian napas.
    static let kunciVoiceOver = "panduanVoiceOver"
    private let pembaca = AVSpeechSynthesizer()

    /// Dengan VoiceOver, arahan disampaikan lewat VoiceOver supaya tidak terdengar dua kali.
    func ucapkan(_ arahan: LocalizedStringResource) {
        let teks = String(localized: arahan)
        if UIAccessibility.isVoiceOverRunning {
            if UserDefaults.standard.object(forKey: Self.kunciVoiceOver) as? Bool ?? true {
                AccessibilityNotification.Announcement(teks).post()
            }
        } else if UserDefaults.standard.bool(forKey: Self.kunci) {
            pembaca.stopSpeaking(at: .immediate)
            let ucapan = AVSpeechUtterance(string: teks)
            ucapan.voice = AVSpeechSynthesisVoice(language: "id-ID")
            ucapan.rate = 0.42
            pembaca.speak(ucapan)
        }
    }

    func diam() { pembaca.stopSpeaking(at: .immediate) }
}

struct TombolPanduanSuara: View {
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @AppStorage(PanduanSuara.kunci) private var suaraMenyala = false
    @AppStorage(PanduanSuara.kunciVoiceOver) private var voiceOverMenyala = true
    let panduan: PanduanSuara

    private var menyala: Bool { voiceOver ? voiceOverMenyala : suaraMenyala }

    var body: some View {
        TombolBulat(
            judul: "Panduan suara",
            gambar: menyala ? Image(systemName: "speaker.wave.2") : Image(.ikonBisu)
        ) {
            if voiceOver { voiceOverMenyala.toggle() } else { suaraMenyala.toggle() }
            if !menyala { panduan.diam() }
        }
        .accessibilityValue(menyala ? Text("Menyala") : Text("Mati"))
    }
}
