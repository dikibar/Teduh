import AVFoundation
import SwiftUI

/// Membacakan arahan dengan suara bawaan perangkat. Mati sampai pengguna menyalakannya.
@MainActor
final class PanduanSuara {
    static let kunci = "panduanSuara"
    private let pembaca = AVSpeechSynthesizer()

    /// Dengan VoiceOver, arahan disampaikan lewat VoiceOver supaya tidak terdengar dua kali.
    func ucapkan(_ arahan: LocalizedStringResource) {
        let teks = String(localized: arahan)
        if UIAccessibility.isVoiceOverRunning {
            AccessibilityNotification.Announcement(teks).post()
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
    @AppStorage(PanduanSuara.kunci) private var menyala = false
    let panduan: PanduanSuara

    var body: some View {
        TombolBulat(
            judul: "Panduan suara",
            gambar: menyala ? Image(systemName: "speaker.wave.2") : Image(.ikonBisu)
        ) {
            menyala.toggle()
            if !menyala { panduan.diam() }
        }
        .accessibilityValue(menyala ? Text("Menyala") : Text("Mati"))
    }
}
