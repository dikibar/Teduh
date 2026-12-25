import SwiftUI

/// Menampilkan `LukisanGerak`. Diam di fase pertama bila Kurangi Gerakan aktif.
struct GambarGerak: View {
    enum Cara: Equatable {
        /// Berulang selama terlihat.
        case hidup
        /// Berjalan satu kali, lalu berhenti di fase terakhir.
        case sekali
        case diam
        /// Di antara dua fase, menurut jam milik layar.
        case pose(dari: Int, ke: Int, bagian: Double)
    }

    let lukisan: LukisanGerak
    var cara: Cara = .hidup
    /// Ruang di sekeliling gambar, supaya bagian yang bergerak keluar kotaknya tidak terpotong.
    var tepi: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    @State private var mulai = Date.now

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: !berjalan)) { waktu in
            let letak = letak(pada: waktu.date)
            Canvas { kuas, ukuran in
                let skala = ukuran.width / (lukisan.ukuran.width + 2 * tepi)
                kuas.scaleBy(x: skala, y: skala)
                kuas.translateBy(x: tepi, y: tepi)
                lukisan.lukis(letak, di: kuas)
            }
            .aspectRatio(
                (lukisan.ukuran.width + 2 * tepi) / (lukisan.ukuran.height + 2 * tepi), contentMode: .fit)
        }
        .accessibilityHidden(true)
    }

    private var berjalan: Bool { !kurangiGerak && (cara == .hidup || cara == .sekali) }

    private func letak(pada waktu: Date) -> [LukisanGerak.Letak] {
        switch cara {
        case .pose(let dari, let ke, let bagian): lukisan.letak(dari: dari, ke: ke, bagian: bagian)
        case .diam: lukisan.fase[0].letak
        // Gerak sekali jalan berhenti di akhirnya, supaya isi yang seharusnya hilang tidak tertinggal.
        case .sekali where kurangiGerak: lukisan.fase[lukisan.fase.count - 1].letak
        case .sekali: lukisan.letak(detik: waktu.timeIntervalSince(mulai), sekali: true)
        case .hidup:
            kurangiGerak ? lukisan.fase[0].letak : lukisan.letak(detik: waktu.timeIntervalSince(mulai))
        }
    }
}
