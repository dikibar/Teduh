import SwiftUI

#if os(watchOS)
    import WatchKit
#endif

/// Lama dan kurva gerak antarmuka, dari "Panduan gerak" di Figma.
extension Animation {
    static let tekan = Animation.easeOut(duration: 0.12)
    static let pilih = Animation.easeOut(duration: 0.2)
    static let titik = Animation.bouncy(duration: 0.3)
    static let geser = Animation.easeOut(duration: 0.3)
    static let penandaTab = Animation.easeOut(duration: 0.35)
    static let jedaSesi = Animation.easeInOut(duration: 0.35)
    static let larut = Animation.easeInOut(duration: 0.45)
    static let adegan = Animation.easeInOut(duration: 0.5)
    /// Pengganti setiap geseran saat Kurangi Gerakan aktif.
    static let larutSingkat = Animation.easeInOut(duration: 0.2)
}

/// Langkah yang sedang tampil dalam satu alur, beserta cara menuju ke sana.
@Observable
@MainActor
final class Rute<Langkah: Equatable> {
    private(set) var kini: Langkah
    fileprivate private(set) var cara = CaraPindah.maju

    init(_ awal: Langkah) { kini = awal }

    func maju(_ tujuan: Langkah) { pindah(tujuan, .maju) }
    func mundur(_ tujuan: Langkah) { pindah(tujuan, .mundur) }
    func larut(_ tujuan: Langkah) { pindah(tujuan, .larut) }

    private func pindah(_ tujuan: Langkah, _ baru: CaraPindah) {
        let tenang = KurangiGerak.aktif
        cara = tenang ? .larut : baru
        withAnimation(tenang ? .larutSingkat : cara == .larut ? .larut : .geser) { kini = tujuan }
    }
}

/// Pilihan Kurangi Gerakan, dibaca di luar tampilan.
private enum KurangiGerak {
    @MainActor static var aktif: Bool {
        #if os(watchOS)
            WKAccessibilityIsReduceMotionEnabled()
        #else
            UIAccessibility.isReduceMotionEnabled
        #endif
    }
}

private enum CaraPindah { case maju, mundur, larut }

/// Menampilkan satu langkah dari `Rute`, bergeser atau melarut saat langkahnya berganti.
struct PanggungAlur<Langkah: Hashable, Isi: View>: View {
    private let rute: Rute<Langkah>
    private let langkah: Langkah
    private let isi: Isi

    /// Isinya dibuat saat itu juga, di body milik alur. Bila closure-nya disimpan dan dijalankan nanti,
    /// layar baru membaca `@State` alur yang sudah usang.
    init(rute: Rute<Langkah>, @ViewBuilder isi: (Langkah) -> Isi) {
        self.rute = rute
        langkah = rute.kini
        self.isi = isi(rute.kini)
    }

    var body: some View {
        ZStack {
            isi
                .id(langkah)
                .transition(PindahLayar(rute: rute))
        }
    }
}

/// Layar yang pergi membaca arah terbaru dari `Rute`. Transisi bawaan memakai arah saat layar itu datang.
private struct PindahLayar<Langkah: Hashable>: Transition {
    let rute: Rute<Langkah>

    func body(content: Content, phase: TransitionPhase) -> some View {
        let cara = rute.cara
        let sisi = cara == .larut ? 0 : phase.value * (cara == .maju ? -1 : 1)
        content
            .opacity(cara == .larut && !phase.isIdentity ? 0 : 1)
            .visualEffect { isi, ruang in isi.offset(x: sisi * ruang.size.width) }
    }
}
