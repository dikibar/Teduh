import SwiftUI
import TeduhCore
import WatchKit

struct SuaraJam: View {
    let pemutar: PemutarSuara
    let selesai: () -> Void

    var body: some View {
        LayarJam(judul: "Suara") {
            Tokoh(karakter: .suara, lebar: 62)
            Text(pemutar.suara.nama)
                .font(.headline)
                .contentTransition(.opacity)
                .animation(.geser, value: pemutar.suara)
            Text(pemutar.gagal ? "Belum bisa diputar" : "Tersimpan di jam")
                .font(.footnote)
                .foregroundStyle(Color(.teksLembut))
        } bawah: {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) { tombol }
                VStack(spacing: 6) { tombol }
            }
        }
        .task { pemutar.putar() }
        .task { await pemutar.pantauGangguan() }
        .task(id: pemutar.jam) { if await pemutar.tungguHabis() { selesai() } }
        .onDisappear { pemutar.berhenti() }
    }

    @ViewBuilder private var tombol: some View {
        Button {
            pemutar.bersuara ? pemutar.jeda() : pemutar.putar()
        } label: {
            LabelIkon(
                judul: pemutar.bersuara ? "Jeda" : "Putar", gambar: pemutar.bersuara ? .ikonPause : .ikonPlay
            )
            .fixedSize()
        }
        .buttonStyle(.krem)
        Button {
            pemutar.ganti(ke: pemutar.suara.berikutnya)
        } label: {
            Text("Ganti").fixedSize()
        }
        .buttonStyle(.gelap)
    }
}
