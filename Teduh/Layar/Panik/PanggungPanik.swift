import SwiftUI
import TeduhCore

/// Siapa yang menemani di bukit pada satu langkah. `nil` untuk layar tanpa adegan.
enum PemeranPanik: Equatable {
    case sendiri, bunga, lantai, bekal, berdua, orang

    init?(_ langkah: AlurPanik.Langkah) {
        switch langkah {
        case .awal, .rasanya: self = .sendiri
        case .cara(.lihat): self = .bunga
        case .cara(.lantai): self = .lantai
        case .cara(.bekal): self = .bekal
        case .mendingan: self = .berdua
        case .berat: self = .orang
        case .cekBadan, .cariBantuan, .sebutLima, .orang, .jadiBekal: return nil
        }
    }
}

/// Bukitnya tetap di tempat selama langkah berganti; hanya penghuninya yang bergeser atau bertukar.
struct PanggungPanik: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let pemeran: PemeranPanik
    let malam: Bool

    var body: some View {
        // Pada teks sangat besar, layarnya memakai latar polos.
        if !ukuranTeks.isAccessibilitySize {
            PanggungAdegan(adegan: .bukit(malam: malam)) {
                BayanganTokoh(
                    warna: Color(.tinta).opacity(malam ? 0.45 : 0.34),
                    ukuran: CGSize(width: 176, height: 20), kabur: 6
                )
                .offset(x: xTokoh + 26, y: 462)
                switch pemeran {
                case .bunga: Bunga().offset(x: 258, y: 336).transition(.opacity)
                case .lantai: LingkarRumput().transition(.opacity)
                case .berdua:
                    TokohHidup(tokoh: .getaran, lebar: 114).offset(x: 262, y: 392).transition(.opacity)
                case .sendiri, .bekal, .orang: EmptyView()
                }
                switch pemeran {
                case .bekal:
                    TokohHidup(tokoh: .bekal, lebar: 228).offset(x: 82, y: 274).transition(.opacity)
                case .orang:
                    TokohHidup(tokoh: .orang, lebar: 222).offset(x: 85, y: 286).transition(.opacity)
                case .sendiri, .bunga, .lantai, .berdua:
                    TokohHidup(tokoh: .sekitar, lebar: 228).offset(x: xTokoh, y: 274).transition(.opacity)
                }
            }
            .accessibilityHidden(true)
        }
    }

    private var xTokoh: CGFloat {
        switch pemeran {
        case .bunga: 34
        case .berdua: 38
        case .sendiri, .lantai, .bekal, .orang: 82
        }
    }
}

/// Bergoyang pelan supaya ada yang bisa diperhatikan.
private struct Bunga: View {
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    @State private var condong = false

    var body: some View {
        Image(.bunga)
            .rotationEffect(.degrees(condong ? 3 : -3), anchor: .bottom)
            .onAppear {
                guard !kurangiGerak else { return }
                withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { condong = true }
            }
    }
}

/// Lingkaran di rumput yang melebar pelan dari kaki, seperti pijakan yang terasa sampai ke tanah.
private struct LingkarRumput: View {
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    private static let lama = 4.0

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: kurangiGerak)) { konteks in
            let waktu = konteks.date.timeIntervalSinceReferenceDate / Self.lama
            ZStack {
                ForEach(0..<3, id: \.self) { nomor in
                    let bagian =
                        kurangiGerak
                        ? Double(nomor) / 3 : (waktu + Double(nomor) / 3).truncatingRemainder(dividingBy: 1)
                    Ellipse()
                        .strokeBorder(.white.opacity(0.9 * (1 - bagian * 0.8)), lineWidth: 3 - bagian)
                        .frame(width: 224 + 148 * bagian, height: 34 + 48 * bagian)
                        .opacity(min(1, bagian * 6) * min(1, (1 - bagian) * 4))
                }
            }
            .frame(width: 393, height: 110)
        }
        .offset(y: 425)
    }
}
