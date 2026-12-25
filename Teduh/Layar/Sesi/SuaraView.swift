import SwiftUI
import TeduhCore

struct SuaraView: View {
    let tutup: (HasilSesi?) -> Void
    let selesai: (HasilSesi) -> Void
    @State private var pemutar: PemutarSuara

    init(
        awal: Suara? = nil, tutup: @escaping (HasilSesi?) -> Void, selesai: @escaping (HasilSesi) -> Void
    ) {
        _pemutar = State(initialValue: PemutarSuara(suara: awal ?? Suara.tersedia.first ?? .hujan))
        self.tutup = tutup
        self.selesai = selesai
    }

    var body: some View {
        LayarSesi(judul: "Suara tenang", warna: Color(.langitSuara), tutup: { akhiri(.terputus, tutup) }) {
        } isi: {
            PanggungTokoh(tokoh: .tokohSuara, lebar: 200).padding(.vertical, 16)
            VStack(spacing: 4) {
                Text(pemutar.suara.nama)
                    .gayaJudul()
                KeteranganSuara(pemutar: pemutar)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
            KendaliSuara(pemutar: pemutar).padding(.vertical, 18)
            VStack(alignment: .leading, spacing: 8) {
                JudulBagian(judul: "Suara lain")
                ForEach(Suara.tersedia.filter { $0 != pemutar.suara }) { satu in
                    Button {
                        pemutar.ganti(ke: satu)
                    } label: {
                        BarisLencana(
                            gambar: .ikonHeadphones, gaya: .mawar, judul: Text(satu.nama),
                            keterangan: satu.diWatch
                                ? Text("Tersimpan di iPhone dan Watch") : Text("Tersimpan di iPhone")
                        ) {
                            Image(.ikonPlay)
                                .resizable()
                                .frame(width: 22, height: 22)
                                .foregroundStyle(Color(.teksUtama))
                                .accessibilityHidden(true)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Memutar suara")
                }
            }
            .padding(.horizontal, 20)
        } bawah: {
            Button("Selesai") { akhiri(.selesai) { hasil in hasil.map(selesai) } }.buttonStyle(.pilTenang)
        }
        .task { pemutar.putar() }
        .task { await pemutar.pantauGangguan() }
        .task(id: pemutar.jam) {
            if await pemutar.tungguHabis() { akhiri(.selesai) { hasil in hasil.map(selesai) } }
        }
        .onDisappear { pemutar.berhenti() }
    }

    /// Suara tidak punya akhir sendiri: menekan Selesai kapan pun berarti selesai.
    private func akhiri(_ status: StatusSesi, _ lanjut: (HasilSesi?) -> Void) {
        let hasil = HasilSesi(mulai: pemutar.mulai, durasi: pemutar.terpakai, status: status)
        pemutar.berhenti()
        lanjut(hasil)
    }
}

private struct KeteranganSuara: View {
    let pemutar: PemutarSuara

    var body: some View {
        Group {
            if pemutar.gagal {
                Text("Suara belum bisa diputar. Coba lagi.")
            } else if pemutar.jam.dijeda {
                Text("Dijeda")
            } else {
                TimelineView(.periodic(from: .now, by: 1)) { konteks in
                    Text("Berhenti sendiri setelah \(menit(pada: konteks.date)) menit")
                }
            }
        }
        .gayaKeterangan()
    }

    private func menit(pada waktu: Date) -> Int {
        max(1, Int((pemutar.jam.sisa(pada: waktu) / 60).rounded(.up)))
    }
}

private struct KendaliSuara: View {
    let pemutar: PemutarSuara

    var body: some View {
        HStack(spacing: 22) {
            Menu {
                ForEach([5, 15, 30, 60], id: \.self) { menit in
                    Button("\(menit) menit") { pemutar.atur(sisa: Double(menit) * 60) }
                }
            } label: {
                bulat(.ikonClock, warna: Color(.diAtasAprikot))
            }
            .accessibilityLabel("Atur waktu berhenti")
            Button {
                pemutar.bersuara ? pemutar.jeda() : pemutar.putar()
            } label: {
                Image(pemutar.bersuara ? .ikonPause : .ikonPlay)
                    .resizable()
                    .frame(width: 30, height: 30)
                    .foregroundStyle(Color(.diAtasTinta))
                    .frame(width: 72, height: 72)
                    .background(Color(.tinta), in: .circle)
            }
            .accessibilityLabel(pemutar.bersuara ? "Jeda" : "Putar")
            Button {
                pemutar.ganti(ke: pemutar.suara.berikutnya)
            } label: {
                bulat(.ikonSkip, warna: Color(.teksUtama))
            }
            .accessibilityLabel("Suara berikutnya")
        }
        .buttonStyle(.plain)
    }

    private func bulat(_ gambar: ImageResource, warna: Color) -> some View {
        Image(gambar)
            .resizable()
            .frame(width: 24, height: 24)
            .foregroundStyle(warna)
            .frame(width: 52, height: 52)
            .background(Color(.lembut), in: .circle)
    }
}
