import SwiftUI
import TeduhCore
import WatchKit

struct SekitarJam: View {
    let selesai: (StatusSesi) -> Void
    @State private var sesi = SesiSekitar()

    var body: some View {
        LayarJam(judul: "Amati") {
            HStack(spacing: 5) {
                ForEach(Indra.allCases) { satu in
                    Capsule()
                        .fill(satu.jumlah >= sesi.indra.jumlah ? Color(.lila) : Color(.timbul))
                        .frame(width: satu == sesi.indra ? 26 : 12, height: 6)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Langkah \(6 - sesi.indra.jumlah) dari 5")
            Tokoh(karakter: .sekitar, lebar: 60)
            Text(sesi.indra.arahan).font(.headline).contentTransition(.opacity)
        } bawah: {
            Button(sesi.indra == .kecap ? "Selesai" : "Berikutnya") {
                WKInterfaceDevice.current().play(.click)
                withAnimation(.geser) { sesi.lanjut() }
                if sesi.selesai { selesai(.selesai) }
            }
            .buttonStyle(.krem)
        }
    }
}
