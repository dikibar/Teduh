import SwiftUI
import TeduhCore

/// Sambutan, enam pertanyaan, izin, lalu saran pertama. Setiap jawaban langsung tersimpan, jadi alur ini bisa dilanjutkan kapan saja.
struct AlurPersonalisasi: View {
    @Environment(RuangTeduh.self) private var ruang
    @State private var langkah: Langkah
    let tutup: () -> Void
    let mulai: (Aktivitas) -> Void
    let pilihLain: () -> Void

    enum Langkah: Hashable {
        case sambutan
        case tanya(Jawaban.Pertanyaan)
        case izin
        case saran
    }

    init(
        awal: Langkah, tutup: @escaping () -> Void, mulai: @escaping (Aktivitas) -> Void,
        pilihLain: @escaping () -> Void
    ) {
        _langkah = State(initialValue: awal)
        self.tutup = tutup
        self.mulai = mulai
        self.pilihLain = pilihLain
    }

    var body: some View {
        switch langkah {
        case .sambutan:
            SambutanView {
                ruang.sudahDisambut = true
                langkah = .tanya(ruang.jawaban.pertanyaanBerikutnya ?? .situasi)
            } langsung: {
                ruang.sudahDisambut = true
                pilihLain()
            }
        case .tanya(let pertanyaan):
            @Bindable var ruang = ruang
            VStack(spacing: 0) {
                KepalaPertanyaan(nomor: pertanyaan.nomor) {
                    if let sebelumnya = pertanyaan.sebelumnya {
                        langkah = .tanya(sebelumnya)
                    } else {
                        tutup()
                    }
                }
                LembarPertanyaan(pertanyaan: pertanyaan, jawaban: $ruang.jawaban) {
                    Button("Lanjut") { lanjut(dari: pertanyaan) }
                        .buttonStyle(.pilTinta)
                        .disabled(!ruang.jawaban.terjawab(pertanyaan))
                        .opacity(ruang.jawaban.terjawab(pertanyaan) ? 1 : 0.4)
                }
            }
            .background(Color(.latarTeduh))
            .id(pertanyaan)
        case .izin:
            IzinView(kembali: { langkah = .tanya(.ajakan) }, lanjut: { langkah = .saran })
        case .saran:
            if let saran = ruang.saran.first {
                SaranPertamaView(
                    aktivitas: saran, napasKurangNyaman: ruang.jawaban.napas == .kurang,
                    mulai: { mulai(saran) },
                    pilihLain: pilihLain)
            }
        }
    }

    private func lanjut(dari pertanyaan: Jawaban.Pertanyaan) {
        if let berikutnya = pertanyaan.berikutnya {
            langkah = .tanya(berikutnya)
        } else if let tertinggal = ruang.jawaban.pertanyaanBerikutnya {
            langkah = .tanya(tertinggal)
        } else {
            // Yang memilih "Jangan dulu" tidak ditanya izin notifikasi.
            langkah = ruang.jawaban.ajakan == .jangan ? .saran : .izin
        }
    }
}

private struct KepalaPertanyaan: View {
    let nomor: Int
    let kembali: () -> Void

    var body: some View {
        let jumlah = Jawaban.Pertanyaan.allCases.count
        HStack(spacing: 20) {
            TombolBulat(judul: "Kembali", gambar: Image(.ikonArrowLeft), aksi: kembali)
            BilahKemajuan(selesai: nomor, jumlah: jumlah)
            Text("\(nomor) dari \(jumlah)")
                .font(.footnote.weight(.medium))
                .foregroundStyle(Color(.teksKedua))
                .fixedSize()
                .frame(minWidth: 52, alignment: .trailing)
        }
        .padding(.horizontal, 20)
    }
}

private struct SambutanView: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let jawab: () -> Void
    let langsung: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { ruang in
                ScrollView {
                    VStack(spacing: 10) {
                        if !ukuranTeks.isAccessibilitySize {
                            Image(.karakterNapas)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: ruang.size.height * 0.62)
                                .padding(.horizontal, -20)
                                .accessibilityHidden(true)
                        }
                        Spacer(minLength: 0)
                        Text("Teduh")
                            .font(.headline)
                            .foregroundStyle(Color(.diAtasLavender))
                        Text("Teman berlatih saat kamu merasa cemas")
                            .font(.title.bold())
                            .foregroundStyle(Color(.teksUtama))
                            .accessibilityAddTraits(.isHeader)
                        Text(
                            "Jawab 6 pertanyaan biar latihannya pas buatmu. Mau langsung berlatih juga boleh."
                        )
                        .font(.subheadline)
                        .foregroundStyle(Color(.teksKedua))
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 16)
                    .frame(maxWidth: .infinity, minHeight: ruang.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            VStack(spacing: 10) {
                Button("Jawab 6 pertanyaan", action: jawab).buttonStyle(.pilTinta)
                Button("Langsung berlatih", action: langsung).buttonStyle(.pilGaris)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .background { LatarAwan() }
    }
}

private struct SaranPertamaView: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let aktivitas: Aktivitas
    let napasKurangNyaman: Bool
    let mulai: () -> Void
    let pilihLain: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !ukuranTeks.isAccessibilitySize {
                        GambarAktivitas(aktivitas: aktivitas, langitPenuh: true)
                            .aspectRatio(353 / 264, contentMode: .fit)
                            .clipShape(.rect(cornerRadius: 28))
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Kita mulai dari \(String(localized: aktivitas.nama))")
                            .font(.title.bold())
                            .foregroundStyle(Color(.teksUtama))
                            .accessibilityAddTraits(.isHeader)
                        alasan
                            .font(.subheadline)
                            .foregroundStyle(Color(.teksKedua))
                    }
                    .padding(.horizontal, 8)
                    HStack(spacing: 16) {
                        Image(.ikonSliders)
                            .resizable()
                            .frame(width: 22, height: 22)
                            .foregroundStyle(Color(.diAtasLavender))
                            .accessibilityHidden(true)
                        Text("Saran ini dari 6 jawabanmu. Kalau berubah pikiran, ubah saja di Profil.")
                            .font(.subheadline)
                            .foregroundStyle(Color(.teksKedua))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(18)
                    .kartu()
                }
                .padding(20)
            }
            VStack(spacing: 10) {
                Button("Mulai \(String(localized: aktivitas.nama))", action: mulai).buttonStyle(.pilTinta)
                Button("Pilih yang lain", action: pilihLain).buttonStyle(.pilGaris)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .background(Color(.latarTeduh))
    }

    private var alasan: Text {
        switch aktivitas {
        case .amatiSekitar:
            napasKurangNyaman
                ? Text(
                    "Kamu bilang fokus ke napas kurang nyaman. Di sini, kamu cukup melihat, menyentuh, dan mendengar."
                )
                : Text("Kamu cukup melihat, menyentuh, dan mendengar yang ada di sekitarmu.")
        case .aturNapas: Text("Kamu bilang nyaman fokus ke napas. Ritmenya bisa kamu pilih sendiri.")
        case .getaranTenang:
            Text("Kamu suka getaran. Buka Teduh di Apple Watch dan rasakan di pergelangan tangan.")
        case .relaksasiOtot: Text("Tegangkan sebentar, lalu lemaskan, satu bagian tubuh setiap kali.")
        case .suaraTenang: Text("Pilih suara yang kamu suka, lalu dengarkan selama yang kamu mau.")
        case .jurnal: Text("Kamu suka menulis. Teduh menemani dengan pertanyaan pendek.")
        case .pesanDiri, .orangTepercaya: Text("Dipilih dari jawabanmu.")
        }
    }
}

struct IzinView: View {
    @Environment(LayananAjakan.self) private var layanan
    let kembali: () -> Void
    let lanjut: () -> Void
    @State private var notifikasi = false
    @State private var detak = false
    @State private var menyimpan = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TombolBulat(judul: "Kembali", gambar: Image(.ikonArrowLeft), aksi: kembali)
                Spacer()
            }
            .padding(.horizontal, 20)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Dua izin, semuanya terserah kamu")
                            .font(.title.bold())
                            .foregroundStyle(Color(.teksUtama))
                            .accessibilityAddTraits(.isHeader)
                        Text("Tanpa keduanya pun, kamu tetap bisa berlatih.")
                            .font(.subheadline)
                            .foregroundStyle(Color(.teksKedua))
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 6)
                    BarisSakelar(
                        gambar: .ikonBell, judul: "Notifikasi",
                        keterangan: Text("Paling banyak sekali sehari, tanpa data pribadi."),
                        menyala: $notifikasi)
                    BarisSakelar(
                        gambar: .ikonPulse, judul: "Data detak jantung",
                        keterangan: Text("Dibandingkan dengan pola pribadimu saat diam."), menyala: $detak)
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Biar kamu tahu")
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(Color(.teksUtama))
                            .accessibilityAddTraits(.isHeader)
                        info(.ikonInfo, "Detak jantung saja tidak bisa memastikan kamu sedang cemas.")
                        info(.ikonLock, "Izin ini terpisah dari lokasi, jurnal, dan AI cloud.")
                        info(.ikonClock, "Teduh butuh beberapa hari untuk mengenal pola pribadimu.")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .kartu(radius: 24)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            VStack(spacing: 4) {
                Button("Simpan pilihan") {
                    menyimpan = true
                    Task {
                        if notifikasi { _ = await layanan.ubahNotifikasi(true) }
                        if detak { _ = await layanan.ubahDetak(true) }
                        lanjut()
                    }
                }
                .buttonStyle(.pilTinta)
                Button("Nanti saja", action: lanjut).buttonStyle(.pilTenang)
            }
            .disabled(menyimpan)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .background(Color(.latarTeduh))
    }

    private func info(_ gambar: ImageResource, _ teks: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(gambar)
                .resizable()
                .frame(width: 20, height: 20)
                .foregroundStyle(Color(.diAtasLavender))
                .accessibilityHidden(true)
            Text(teks).font(.subheadline).foregroundStyle(Color(.teksKedua))
        }
    }
}

struct BarisSakelar: View {
    let gambar: ImageResource
    let judul: LocalizedStringKey
    let keterangan: Text
    @Binding var menyala: Bool

    var body: some View {
        Toggle(isOn: $menyala) {
            HStack(spacing: 14) {
                Lencana(gambar: Image(gambar), gaya: .lavender)
                VStack(alignment: .leading, spacing: 2) {
                    Text(judul)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(Color(.teksUtama))
                    keterangan
                        .font(.subheadline)
                        .foregroundStyle(Color(.teksKedua))
                }
            }
        }
        .tint(Color(.sakelar))
        .padding(.leading, 14)
        .padding(.trailing, 16)
        .padding(.vertical, 12)
        .kartu()
    }
}
