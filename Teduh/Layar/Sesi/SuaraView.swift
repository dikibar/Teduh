import SwiftUI
import TeduhCore

struct SuaraView: View {
    enum Sumber { case teduh, musikku }

    @Environment(MusikPengguna.self) private var musik
    let tutup: (HasilSesi?) -> Void
    let selesai: (HasilSesi) -> Void
    @State private var pemutar: PemutarSuara
    @State private var sumber: Sumber
    @State private var daftar: MusikPengguna.Daftar?
    @State private var menit: Int? = MusikPengguna.pilihanMenit[0]

    init(
        awal: Suara? = nil, sumber: Sumber = .teduh, tutup: @escaping (HasilSesi?) -> Void,
        selesai: @escaping (HasilSesi) -> Void
    ) {
        _pemutar = State(initialValue: PemutarSuara(suara: awal ?? Suara.tersedia.first ?? .hujan))
        _sumber = State(initialValue: sumber)
        self.tutup = tutup
        self.selesai = selesai
    }

    var body: some View {
        LayarSesi(
            judul: "Suara tenang", warna: sumber == .teduh ? Color(.langitSuara) : nil,
            tutup: { akhiri(.terputus, tutup) }
        ) {
        } isi: {
            PilihanSumber(sumber: sumber, pilih: pindah).padding(.horizontal, 20).zIndex(1)
            switch sumber {
            case .teduh: SuaraTeduh(pemutar: pemutar).transition(.opacity)
            case .musikku:
                MusikkuView(terpilih: $daftar, menit: $menit)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .transition(.opacity)
                Spacer(minLength: 0)
            }
        } bawah: {
            if sumber == .musikku, let daftar { tombolMusik(daftar) }
            if sumber == .teduh || musik.terpakai > 0 {
                Button("Selesai", action: rampung).buttonStyle(.pilTenang)
            }
        }
        .task { if sumber == .teduh { pemutar.putar() } }
        .task { await pemutar.pantauGangguan() }
        .task(id: pemutar.jam) { if await pemutar.tungguHabis() { rampung() } }
        .onDisappear {
            pemutar.berhenti()
            musik.berhenti()
        }
    }

    private func tombolMusik(_ daftar: MusikPengguna.Daftar) -> some View {
        Button {
            if musik.berputar { musik.jeda() } else { musik.putar(daftar, menit: menit) }
        } label: {
            LabelPil(
                judul: musik.berputar ? "Jeda" : "Putar \(daftar.nama)",
                gambar: musik.berputar ? .ikonPause : .ikonPlay)
        }
        .buttonStyle(.pilTinta)
        .onChange(of: daftar) { musik.jeda() }
    }

    private func pindah(_ baru: Sumber) {
        guard baru != sumber else { return }
        withAnimation(.larut) { sumber = baru }
        switch baru {
        case .teduh:
            musik.jeda()
            pemutar.putar()
        case .musikku: pemutar.jeda()
        }
    }

    private func rampung() { akhiri(.selesai) { hasil in hasil.map(selesai) } }

    /// Suara tidak punya akhir sendiri: menekan Selesai kapan pun berarti selesai.
    private func akhiri(_ status: StatusSesi, _ lanjut: (HasilSesi?) -> Void) {
        let hasil = HasilSesi(
            mulai: pemutar.mulai, durasi: pemutar.terpakai + musik.terpakai, status: status)
        pemutar.berhenti()
        musik.berhenti()
        lanjut(hasil)
    }
}

private struct PilihanSumber: View {
    let sumber: SuaraView.Sumber
    let pilih: (SuaraView.Sumber) -> Void

    var body: some View {
        HStack(spacing: 8) {
            Kepingan(judul: "Suara Teduh", terpilih: sumber == .teduh) { pilih(.teduh) }
            Kepingan(judul: "Musikku", terpilih: sumber == .musikku) { pilih(.musikku) }
        }
        .frame(maxWidth: .infinity, alignment: sumber == .teduh ? .center : .leading)
        .sensoryFeedback(.selection, trigger: sumber)
    }
}

private struct SuaraTeduh: View {
    let pemutar: PemutarSuara

    var body: some View {
        PanggungTokoh(tokoh: .suara, cara: pemutar.bersuara ? .hidup : .diam, lebar: 186)
            .padding(.top, -14)
            .padding(.bottom, 4)
        VStack(spacing: 4) {
            Text(pemutar.suara.nama)
                .gayaJudul()
                .contentTransition(.opacity)
                .animation(.geser, value: pemutar.suara)
            KeteranganSuara(pemutar: pemutar)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 20)
        KendaliSuara(pemutar: pemutar).padding(.vertical, 14)
        VStack(alignment: .leading, spacing: 10) {
            JudulBagian(judul: "Suara lain")
            ForEach(Suara.tersedia.filter { $0 != pemutar.suara }) { satu in
                Button {
                    withAnimation(.geser) { pemutar.ganti(ke: satu) }
                } label: {
                    BarisLencana(
                        gambar: .ikonHeadphones, gaya: .mawar, judul: Text(satu.nama),
                        keterangan: satu.diWatch
                            ? Text("Tersimpan di iPhone dan Watch") : Text("Tersimpan di iPhone")
                    ) {
                        Image(.ikonPlay)
                            .resizable()
                            .frame(width: 20, height: 20)
                            .foregroundStyle(Color(.teksUtama))
                            .accessibilityHidden(true)
                    }
                }
                .buttonStyle(.tekan)
                .accessibilityHint("Memutar suara")
            }
        }
        .padding(.horizontal, 20)
    }
}

private struct KeteranganSuara: View {
    let pemutar: PemutarSuara

    var body: some View {
        Group {
            if pemutar.gagal {
                Text("Suara belum bisa diputar. Coba lagi.")
            } else if pemutar.jam.dijeda {
                Text("Lagi dijeda")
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
        HStack(spacing: 18) {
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
                    .id(pemutar.bersuara)
                    .transition(.opacity)
                    .foregroundStyle(Color(.diAtasTinta))
                    .frame(width: 72, height: 72)
                    .background(Color(.tinta), in: .circle)
                    .animation(.easeOut(duration: 0.18), value: pemutar.bersuara)
            }
            .accessibilityLabel(pemutar.bersuara ? "Jeda" : "Putar")
            Button {
                withAnimation(.geser) { pemutar.ganti(ke: pemutar.suara.berikutnya) }
            } label: {
                bulat(.ikonSkip, warna: Color(.teksUtama))
            }
            .accessibilityLabel("Suara berikutnya")
        }
        .buttonStyle(.tekan)
        .sensoryFeedback(.selection, trigger: pemutar.bersuara)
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
