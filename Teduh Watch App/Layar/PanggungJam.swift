import SwiftUI

/// Tumpukan layar di Watch. Dari layar mana pun, alur yang selesai bisa langsung pulang ke layar pertama.
struct PanggungJam<Akar: View>: View {
    @State private var jalur: JalurJam
    private let akar: Akar

    /// - Parameter keluar: Terisi bila seluruh tumpukannya bisa ditutup, seperti saat dibuka dari notifikasi.
    init(keluar: (() -> Void)? = nil, @ViewBuilder akar: () -> Akar) {
        _jalur = State(initialValue: JalurJam(keluar: keluar))
        self.akar = akar()
    }

    var body: some View {
        NavigationStack(path: $jalur.isi) { akar.tujuanJam() }.environment(jalur)
    }
}

@Observable
@MainActor
final class JalurJam {
    fileprivate var isi: [Tujuan] = []
    @ObservationIgnored private let keluar: (() -> Void)?

    fileprivate init(keluar: (() -> Void)?) { self.keluar = keluar }

    func pulang() {
        if let keluar { keluar() } else { isi = [] }
    }
}
