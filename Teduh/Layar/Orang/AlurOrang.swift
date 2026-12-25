import SwiftUI
import TeduhCore

/// Dari daftar orang sampai aplikasi Pesan atau Telepon. Teduh tidak pernah mengirim sendiri dan tidak membaca lokasi.
struct AlurOrang: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(Koneksi.self) private var koneksi
    @Environment(\.openURL) private var bukaAlamat
    @State private var langkah: Langkah
    @State private var isiPesan: String
    @State private var draf: OrangTepercaya?
    @State private var gagal = false
    let tutup: () -> Void
    let mulai: (Aktivitas) -> Void

    enum Cara { case pesan, telepon }

    enum Langkah {
        case daftar
        case atur(OrangTepercaya, baru: Bool)
        case hubungi(OrangTepercaya, Cara)
        case lokasi(OrangTepercaya)
        case lokasiLangsung(OrangTepercaya)
        case tanpaLokasi(OrangTepercaya)
        case sesudah(OrangTepercaya)
    }

    init(awal: Langkah = .daftar, tutup: @escaping () -> Void, mulai: @escaping (Aktivitas) -> Void) {
        _langkah = State(initialValue: awal)
        _isiPesan = State(
            initialValue: { if case .hubungi(let orang, _) = awal { orang.pesan } else { "" } }())
        self.tutup = tutup
        self.mulai = mulai
    }

    var body: some View {
        isi
            .sheet(item: $draf) { orang in
                DrafPesan(nomor: orang.nomor, isi: isiPesan) { lanjut in
                    draf = nil
                    if lanjut { langkah = .sesudah(orang) }
                }
                .ignoresSafeArea()
            }
            .alert("Aplikasinya tidak bisa dibuka", isPresented: $gagal) {
                Button("Tutup", role: .cancel) {}
            } message: {
                Text("Di iPhone ini Pesan atau Telepon belum bisa dipakai. Latihan lain tetap ada, kok.")
            }
    }

    @ViewBuilder private var isi: some View {
        switch langkah {
        case .daftar:
            DaftarOrangView(
                tutup: tutup, atur: { langkah = .atur($0, baru: $1) },
                hubungi: { orang, cara in
                    isiPesan = orang.pesan
                    langkah = .hubungi(orang, cara)
                })
        case .atur(let orang, let baru):
            AturOrangView(orang: orang, baru: baru) { langkah = .daftar }
        case .hubungi(let orang, let cara):
            HubungiView(
                orang: orang, cara: cara, pesan: $isiPesan, kembali: { langkah = .daftar },
                lokasi: { langkah = .lokasi(orang) }, kirim: { tulis(kepada: orang) },
                telepon: { buka(orang.alamatTelepon) })
        case .lokasi(let orang):
            PilihLokasiView(
                orang: orang, kembali: { langkah = .hubungi(orang, .pesan) },
                pin: { bukaPesanBerlokasi(orang) }, langsung: { langkah = .lokasiLangsung(orang) },
                tanpa: { tulis(kepada: orang) })
        case .lokasiLangsung(let orang):
            LokasiLangsungView(
                orang: orang, kembali: { langkah = .lokasi(orang) }, lanjut: { bukaPesanBerlokasi(orang) })
        case .tanpaLokasi(let orang):
            LokasiTidakAdaView(
                tutup: { langkah = .hubungi(orang, .pesan) }, lanjut: { tulis(kepada: orang) })
        case .sesudah(let orang):
            SetelahPesanView(
                orang: orang, aktivitas: ruang.saran.first { $0 != .getaranTenang } ?? .amatiSekitar,
                buka: { buka(orang.alamatPesan()) }, tutup: tutup, mulai: mulai)
        }
    }

    private func tulis(kepada orang: OrangTepercaya) {
        if DrafPesan.tersedia {
            draf = orang
        } else {
            buka(orang.alamatPesan(isi: isiPesan)) { langkah = .sesudah(orang) }
        }
    }

    /// Pin atau satu jam dipilih sendiri di Pesan, karena sistem tidak mengizinkan aplikasi lain memilihkannya.
    private func bukaPesanBerlokasi(_ orang: OrangTepercaya) {
        guard koneksi.tersambung else {
            langkah = .tanpaLokasi(orang)
            return
        }
        buka(orang.alamatPesan(isi: isiPesan)) { langkah = .sesudah(orang) }
    }

    private func buka(_ alamat: URL?, berhasil: @escaping () -> Void = {}) {
        guard let alamat else {
            gagal = true
            return
        }
        bukaAlamat(alamat) { diterima in
            if diterima { berhasil() } else { gagal = true }
        }
    }
}

struct Avatar: View {
    let orang: OrangTepercaya
    let gaya: Lencana.Gaya
    var ukuran: CGFloat = 48

    var body: some View {
        Text(orang.inisial)
            .font(.system(size: ukuran * 0.36, weight: .semibold))
            .foregroundStyle(gaya.warnaDepan)
            .frame(width: ukuran, height: ukuran)
            .background(gaya.warnaLatar, in: .circle)
            .accessibilityHidden(true)
    }
}

extension RuangTeduh {
    /// Warna mengikuti urutan di daftar, supaya orang yang sama selalu berwarna sama.
    fileprivate func gaya(_ satu: OrangTepercaya) -> Lencana.Gaya {
        let urutan: [Lencana.Gaya] = [.lavender, .aprikot, .mint, .mawar, .mentega]
        return urutan[(orang.firstIndex { $0.id == satu.id } ?? orang.count) % urutan.count]
    }
}

private struct KepalaOrang: View {
    @Environment(RuangTeduh.self) private var ruang
    let orang: OrangTepercaya

    var body: some View {
        VStack(spacing: 8) {
            Avatar(orang: orang, gaya: ruang.gaya(orang), ukuran: 76)
            Text(orang.nama).font(.title3.bold()).foregroundStyle(Color(.teksUtama))
            if !orang.hubungan.isEmpty {
                Text(orang.hubungan).font(.subheadline).foregroundStyle(Color(.teksKedua))
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

private struct KolomPesan: View {
    let judul: LocalizedStringKey
    @Binding var teks: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(judul)
                .font(.subheadline)
                .foregroundStyle(Color(.teksKedua))
                .padding(.leading, 8)
                .accessibilityHidden(true)
            TextField(
                "Tulis pesanmu", text: $teks,
                prompt: Text("Tulis pesanmu").foregroundStyle(Color(.teksKedua)), axis: .vertical
            )
            .font(.callout)
            .lineLimit(1...6)
            .foregroundStyle(Color(.teksUtama))
            .padding(.horizontal, 21)
            .padding(.vertical, 19)
            .permukaanPilihan(
                terpilih: false, dasar: Color(.kartuTeduh), garis: Color(.violet), radius: 24
            )
            .accessibilityLabel(judul)
        }
    }
}

private struct DaftarOrangView: View {
    @Environment(RuangTeduh.self) private var ruang
    let tutup: () -> Void
    let atur: (OrangTepercaya, _ baru: Bool) -> Void
    let hubungi: (OrangTepercaya, AlurOrang.Cara) -> Void
    @State private var memilih = false

    var body: some View {
        LayarSesi(judul: "Orang tepercaya", tutup: tutup) {
            if !ruang.orang.isEmpty {
                TombolBulat(judul: "Tambah orang", gambar: Image(.ikonPlus)) { memilih = true }
            }
        } isi: {
            if ruang.orang.isEmpty {
                PanggungTokoh(tokoh: .tokohOrang).padding(.vertical, 16)
            }
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(ruang.orang.isEmpty ? "Siapa yang nyaman kamu hubungi?" : "Mau ngobrol sama siapa?")
                        .font(.title.bold())
                        .foregroundStyle(Color(.teksUtama))
                        .accessibilityAddTraits(.isHeader)
                    Text(
                        ruang.orang.isEmpty
                            ? "Pilih satu orang dulu, lalu siapkan pesannya saat kamu sedang tenang."
                            : "Pesannya sudah siap, tinggal pilih orangnya."
                    )
                    .font(.subheadline)
                    .foregroundStyle(Color(.teksKedua))
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 4)
                ForEach(ruang.orang) { satu in
                    KartuOrangTepercaya(
                        orang: satu, gaya: ruang.gaya(satu), atur: { atur(satu, false) },
                        hubungi: { hubungi(satu, $0) })
                }
                if ruang.orang.isEmpty {
                    BarisInfo(
                        gambar: .ikonShield,
                        teks: Text("Teduh hanya melihat kontak yang kamu pilih. Mereka tidak diberi tahu.")
                    )
                    .padding(.horizontal, 8)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Spacer(minLength: 0)
        } bawah: {
            if ruang.orang.isEmpty {
                Button("Pilih dari Kontak") { memilih = true }.buttonStyle(.pilTinta)
            }
        }
        .background {
            PemilihKontak(tampil: $memilih) { atur($0, true) }.frame(width: 1, height: 1)
        }
    }
}

private struct KartuOrangTepercaya: View {
    let orang: OrangTepercaya
    let gaya: Lencana.Gaya
    let atur: () -> Void
    let hubungi: (AlurOrang.Cara) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    identitas
                    Spacer(minLength: 0)
                    tombol
                }
                VStack(alignment: .leading, spacing: 8) {
                    identitas
                    HStack { tombol }
                }
            }
            Button(action: atur) {
                Text(orang.pesan.isEmpty ? String(localized: "Siapkan pesannya") : orang.pesan)
                    .font(.subheadline)
                    .foregroundStyle(Color(.teksKedua))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: 20, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color(.latarTeduh), in: .rect(cornerRadius: 16))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Ubah pesan untuk \(orang.nama)")
            .accessibilityValue(orang.pesan)
        }
        .padding(19)
        .kartu(radius: 24)
    }

    private var identitas: some View {
        HStack(spacing: 12) {
            Avatar(orang: orang, gaya: gaya)
            VStack(alignment: .leading, spacing: 2) {
                Text(orang.nama).font(.callout.weight(.semibold)).foregroundStyle(Color(.teksUtama))
                if !orang.hubungan.isEmpty {
                    Text(orang.hubungan).font(.subheadline).foregroundStyle(Color(.teksKedua))
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var tombol: some View {
        TombolBulat(judul: "Pesan ke \(orang.nama)", gambar: Image(.ikonMessage)) { hubungi(.pesan) }
        TombolBulat(judul: "Telepon \(orang.nama)", gambar: Image(.ikonPhone)) { hubungi(.telepon) }
    }
}

private struct AturOrangView: View {
    @Environment(RuangTeduh.self) private var ruang
    let baru: Bool
    let kembali: () -> Void
    @State private var orang: OrangTepercaya
    @State private var konfirmasiHapus = false
    private static let contoh: [(judul: LocalizedStringResource, isi: LocalizedStringResource)] = [
        ("Bisa telepon?", "Aku butuh teman bicara. Kamu bisa telepon sebentar?"),
        ("Temani aku sebentar", "Lagi berat nih. Temani ngobrol sebentar, ya?"),
        ("Aku mau cerita", "Aku mau cerita. Kabari aku kalau kamu lagi longgar, ya."),
    ]

    init(orang: OrangTepercaya, baru: Bool, kembali: @escaping () -> Void) {
        _orang = State(initialValue: orang)
        self.baru = baru
        self.kembali = kembali
    }

    var body: some View {
        LayarSesi(judul: "Pesan untuk \(orang.nama)", tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 18) {
                VStack(spacing: 8) {
                    Avatar(orang: orang, gaya: ruang.gaya(orang), ukuran: 76)
                    Text(orang.nama).font(.title3.bold()).foregroundStyle(Color(.teksUtama))
                    TextField(
                        "Hubungan", text: $orang.hubungan,
                        prompt: Text("Hubungan, misalnya teman dekat").foregroundStyle(Color(.teksKedua))
                    )
                    .font(.subheadline)
                    .foregroundStyle(Color(.teksKedua))
                    .multilineTextAlignment(.center)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
                    .accessibilityLabel("Hubungan")
                }
                .frame(maxWidth: .infinity)
                KolomPesan(judul: "Pesan siap pakai", teks: $orang.pesan)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Bingung mulai dari mana? Coba ini")
                        .font(.subheadline)
                        .foregroundStyle(Color(.teksKedua))
                        .padding(.leading, 8)
                    SusunanAlir(jarakBaris: 8) {
                        ForEach(Self.contoh, id: \.judul.key) { satu in
                            let isi = String(localized: satu.isi)
                            Kepingan(judul: satu.judul, terpilih: orang.pesan == isi) { orang.pesan = isi }
                        }
                    }
                }
                BarisInfo(
                    gambar: .ikonInfo,
                    teks: Text(
                        "Menyimpan \(orang.nama) tidak berarti lokasimu dibagikan. Teduh selalu tanya dulu."))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            Spacer(minLength: 0)
        } bawah: {
            Button("Simpan pesan") {
                orang.pesan = orang.pesan.trimmingCharacters(in: .whitespacesAndNewlines)
                ruang.simpan(orang)
                kembali()
            }
            .buttonStyle(.pilTinta)
            if !baru {
                Button("Hapus dari daftar") { konfirmasiHapus = true }.buttonStyle(.pilTenang)
            }
        }
        .confirmationDialog(
            "Hapus \(orang.nama) dari daftar?", isPresented: $konfirmasiHapus, titleVisibility: .visible
        ) {
            Button("Hapus", role: .destructive) {
                ruang.hapus(orang)
                kembali()
            }
        } message: {
            Text("Kontaknya di iPhone tidak ikut terhapus.")
        }
    }
}

private struct HubungiView: View {
    let orang: OrangTepercaya
    @State var cara: AlurOrang.Cara
    @Binding var pesan: String
    let kembali: () -> Void
    let lokasi: () -> Void
    let kirim: () -> Void
    let telepon: () -> Void

    var body: some View {
        LayarSesi(judul: "Hubungi \(orang.nama)", tutup: kembali) {
        } isi: {
            VStack(spacing: 16) {
                KepalaOrang(orang: orang)
                HStack(spacing: 8) {
                    Kepingan(judul: "Kirim pesan", terpilih: cara == .pesan) { cara = .pesan }
                    Kepingan(judul: "Telepon", terpilih: cara == .telepon) { cara = .telepon }
                }
                if cara == .pesan {
                    KolomPesan(judul: "Pesan", teks: $pesan)
                    Button(action: lokasi) {
                        BarisLencana(
                            gambar: .ikonPin, judul: Text("Lokasi tidak disertakan"),
                            keterangan: Text("Tambahkan kalau kamu mau.")
                        ) { Panah() }
                    }
                    .buttonStyle(.plain)
                    BarisInfo(
                        gambar: .ikonShield, teks: Text("Detak jantung dan jurnalmu tidak ikut terkirim."))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            Spacer(minLength: 0)
        } bawah: {
            Text(
                cara == .pesan
                    ? "Pesannya belum terkirim sampai kamu menekan Kirim di aplikasi Pesan."
                    : "Aplikasi Telepon akan terbuka."
            )
            .font(.subheadline)
            .foregroundStyle(Color(.teksKedua))
            .multilineTextAlignment(.center)
            if cara == .pesan {
                Button(action: kirim) { LabelPil(judul: "Lanjut ke Pesan", gambar: .ikonMessage) }
                    .buttonStyle(.pilTinta)
            } else {
                Button(action: telepon) { LabelPil(judul: "Telepon \(orang.nama)", gambar: .ikonPhone) }
                    .buttonStyle(.pilTinta)
            }
        }
    }
}

private struct GambarPeta: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let gambar: ImageResource

    var body: some View {
        if !ukuranTeks.isAccessibilitySize {
            // Hanya ilustrasi, bukan lokasi pengguna.
            Image(gambar).resizable().scaledToFit().clipShape(.rect(cornerRadius: 28)).accessibilityHidden(
                true)
        }
    }
}

private struct PilihLokasiView: View {
    let orang: OrangTepercaya
    let kembali: () -> Void
    let pin: () -> Void
    let langsung: () -> Void
    let tanpa: () -> Void
    /// Selalu kembali ke pin setiap kali layar ini dibuka.
    @State private var satuJam = false

    var body: some View {
        LayarSesi(judul: "Bagikan lokasi", tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 11) {
                GambarPeta(gambar: .peta)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Kirim lokasimu ke \(orang.nama)?")
                        .font(.title.bold())
                        .foregroundStyle(Color(.teksUtama))
                        .accessibilityAddTraits(.isHeader)
                    Text("Teduh selalu tanya dulu setiap kali.")
                        .font(.subheadline)
                        .foregroundStyle(Color(.teksKedua))
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                BarisPilihan(
                    judul: "Pin sekali kirim",
                    keterangan:
                        "\(orang.nama) melihat posisimu saat dikirim saja. Titiknya tidak ikut bergerak.",
                    terpilih: !satuJam
                ) { satuJam = false }
                BarisPilihan(
                    judul: "Lokasi langsung selama 1 jam",
                    keterangan: "Hanya kali ini. Bisa berhenti kapan saja.", terpilih: satuJam
                ) { satuJam = true }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Spacer(minLength: 0)
        } bawah: {
            if !satuJam {
                Text("Di aplikasi Pesan, cek lagi penerimanya dan pilih pin.")
                    .font(.subheadline)
                    .foregroundStyle(Color(.teksKedua))
                    .multilineTextAlignment(.center)
            }
            Button(action: satuJam ? langsung : pin) {
                LabelPil(
                    judul: satuJam ? "Lanjut" : "Lanjut ke Pesan", gambar: satuJam ? .ikonPin : .ikonMessage)
            }
            .buttonStyle(.pilTinta)
            Button("Kirim pesan tanpa lokasi", action: tanpa).buttonStyle(.pilTenang)
        }
    }
}

private struct LokasiLangsungView: View {
    let orang: OrangTepercaya
    let kembali: () -> Void
    let lanjut: () -> Void

    var body: some View {
        LayarSesi(judul: "Bagikan lokasi", tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 12) {
                GambarPeta(gambar: .petaLangsung)
                Text("\(orang.nama) bisa mengikuti lokasimu selama 1 jam")
                    .font(.title.bold())
                    .foregroundStyle(Color(.teksUtama))
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, 8)
                VStack(spacing: 14) {
                    baris("Penerima", Text(orang.nama))
                    baris("Jenis", Text("Lokasi langsung"))
                    baris("Durasi", Text("1 jam"))
                }
                .padding(20)
                .kartu(radius: 24)
                VStack(alignment: .leading, spacing: 10) {
                    BarisInfo(
                        gambar: .ikonMessage,
                        teks: Text("Di aplikasi Pesan, cek lagi penerimanya dan pilih durasi 1 jam."))
                    BarisInfo(
                        gambar: .ikonStop,
                        teks: Text(
                            "Mau berhenti lebih awal? Buka percakapan \(orang.nama) di Pesan, lalu hentikan berbagi lokasi."
                        ))
                    BarisInfo(
                        gambar: .ikonPin, teks: Text("Lain kali, Teduh tetap mulai dari pin sekali kirim."))
                }
                .padding(.horizontal, 8)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Spacer(minLength: 0)
        } bawah: {
            Button(action: lanjut) { LabelPil(judul: "Lanjut ke Pesan", gambar: .ikonMessage) }
                .buttonStyle(.pilTinta)
            Button("Pakai pin sekali kirim", action: kembali).buttonStyle(.pilGaris)
        }
    }

    private func baris(_ judul: LocalizedStringKey, _ nilai: Text) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(judul).font(.subheadline).foregroundStyle(Color(.teksKedua))
            Spacer(minLength: 0)
            nilai
                .font(.callout.weight(.semibold))
                .foregroundStyle(Color(.teksUtama))
                .multilineTextAlignment(.trailing)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Judul dan keterangan rata tengah di bawah karakter.
struct JudulTengah: View {
    let judul: Text
    let keterangan: Text

    var body: some View {
        VStack(spacing: 6) {
            judul
                .font(.title.bold())
                .foregroundStyle(Color(.teksUtama))
                .accessibilityAddTraits(.isHeader)
            keterangan.font(.subheadline).foregroundStyle(Color(.teksKedua))
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 8)
    }
}

private struct SetelahPesanView: View {
    @Environment(RuangTeduh.self) private var ruang
    let orang: OrangTepercaya
    let aktivitas: Aktivitas
    let buka: () -> Void
    let tutup: () -> Void
    let mulai: (Aktivitas) -> Void

    var body: some View {
        LayarSesi(silang: true, warna: Color(.lavender), tutup: tutup) {
        } isi: {
            PanggungTokoh(tokoh: .tokohOrang, lebar: 192).padding(.vertical, 16)
            VStack(alignment: .leading, spacing: 14) {
                JudulTengah(
                    judul: Text("Cek pesanmu untuk \(orang.nama)"),
                    keterangan: Text(
                        "Teduh cuma membukakan aplikasi Pesan, jadi tidak tahu pesan atau lokasimu sudah terkirim atau belum."
                    ))
                JudulBagian(judul: "Sambil menunggu, mau coba ini?").padding(.top, 6)
                Button {
                    mulai(aktivitas)
                } label: {
                    BarisBergambar(aktivitas: aktivitas, keterangan: aktivitas.keterangan(ruang))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 12)
        } bawah: {
            Button(action: buka) { LabelPil(judul: "Buka Pesan lagi", gambar: .ikonMessage) }
                .buttonStyle(.pilTinta)
            Button("Selesai", action: tutup).buttonStyle(.pilGaris)
        }
    }
}

private struct LokasiTidakAdaView: View {
    let tutup: () -> Void
    let lanjut: () -> Void

    var body: some View {
        LayarSesi(silang: true, warna: Color(.mentega), tutup: tutup) {
        } isi: {
            PanggungTokoh(tokoh: .tokohOrang, lebar: 192).padding(.vertical, 20)
            VStack(spacing: 14) {
                JudulTengah(
                    judul: Text("Lokasimu belum bisa dibagikan"),
                    keterangan: Text(
                        "iPhone ini sedang tidak terhubung. Pesanmu tetap bisa dikirim tanpa lokasi."))
                VStack(alignment: .leading, spacing: 12) {
                    BarisInfo(
                        gambar: .ikonOffline,
                        teks: Text("Saat koneksi kembali, Teduh tidak mengirim apa pun sendiri."))
                    BarisInfo(
                        gambar: .ikonLock, teks: Text("Lokasi baru terkirim kalau kamu yang memulai lagi."))
                }
                .padding(20)
                .kartu(radius: 24)
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 12)
        } bawah: {
            Button("Lanjut tanpa lokasi", action: lanjut).buttonStyle(.pilTinta)
            Button("Batal", action: tutup).buttonStyle(.pilGaris)
        }
    }
}
