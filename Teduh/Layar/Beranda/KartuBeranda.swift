import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Kartu di dasar Beranda. Isinya mengikuti hal yang paling perlu ditawarkan.
struct KartuBeranda: View {
    let keadaan: KeadaanBeranda
    let buka: (TujuanBeranda) -> Void

    var body: some View {
        if keadaan.pakaiLuring {
            KartuLuring(buka: buka)
        } else {
            switch keadaan.isi {
            case .tempat(.pohon): KartuPohon(waktu: keadaan.waktu, buka: buka)
            case .tempat(.kolam): KartuKolam(buka: buka)
            case .tempat(.teras): KartuTeras(waktu: keadaan.waktu, buka: buka)
            case .tempat(.meja): KartuMeja(waktu: keadaan.waktu, buka: buka)
            case .pertanyaan: KartuPertanyaanBeranda { buka(.pertanyaan) }
            case .bukaTitipan(let siap): KartuBukaTitipan(siap: siap, buka: buka)
            case .bekal(let satu): KartuBekalSiap(bekal: satu, buka: buka)
            case .titipLagi(let satu): KartuTitipLagi(titipan: satu, buka: buka)
            }
        }
    }
}

/// Judul, keterangan, isi, lalu tombol. Gelap di atas adegan malam.
private struct RangkaKartuBeranda<Isi: View, Aksi: View>: View {
    @Environment(\.diKartuMalam) private var malam
    let judul: Text
    let keterangan: Text
    @ViewBuilder let isi: Isi
    @ViewBuilder let aksi: Aksi

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                judul
                    .font(.title3.bold())
                    .foregroundStyle(malam ? Color(.diAtasTinta) : Color(.teksUtama))
                    .accessibilityAddTraits(.isHeader)
                keterangan
                    .font(.subheadline)
                    .foregroundStyle(malam ? Color(.teksMalam) : Color(.teksKedua))
            }
            .padding(.horizontal, 4)
            isi
            PasanganPil { aksi }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            malam ? Color(.malam) : Color(.latarTeduh), in: .rect(cornerRadius: Ukuran.radiusBesar))
    }
}

extension ButtonStyle where Self == GayaPil {
    /// Tombol di kartu Beranda 4 pt lebih pendek daripada tombol di layar penuh.
    fileprivate static var utamaBeranda: GayaPil { GayaPil(jenis: .tinta, tinggi: 52) }
    fileprivate static var keduaBeranda: GayaPil { GayaPil(jenis: .garis, tinggi: 52) }
}

private struct TombolPilihLain: View {
    let aksi: () -> Void

    var body: some View {
        Button("Pilih yang lain", action: aksi).buttonStyle(.keduaBeranda)
    }
}

private struct KartuPohon: View {
    let waktu: WaktuAdegan
    let buka: (TujuanBeranda) -> Void

    var body: some View {
        RangkaKartuBeranda(
            judul: Text(judul), keterangan: Text("Amati sekitar, \(SesiSekitar.menit) menit")
        ) {
            LangkahIndra()
        } aksi: {
            Button("Mulai") { buka(.latihan(.amatiSekitar)) }.buttonStyle(.utamaBeranda)
            TombolPilihLain { buka(.pilihLain) }
        }
    }

    private var judul: LocalizedStringResource {
        switch waktu {
        case .pagi: "Mulai dari 5 hal yang kamu lihat"
        case .siang, .sore: "Cari 5 warna di sekitarmu"
        case .malam: "Cari 5 benda di dekatmu"
        }
    }
}

private struct LangkahIndra: View {
    @Environment(\.diKartuMalam) private var malam
    @Environment(\.dynamicTypeSize) private var ukuranTeks

    var body: some View {
        // Judul kartu sudah menyebut langkah pertamanya.
        if !ukuranTeks.isAccessibilitySize {
            HStack(spacing: 8) {
                ForEach(Indra.allCases) { indra in
                    VStack(spacing: 3) {
                        Text(indra.jumlah, format: .number)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(indra == Indra.allCases.first ? .white : Color(.diAtasMint))
                            .frame(width: 34, height: 34)
                            .background(
                                indra == Indra.allCases.first ? Color(.diAtasMint) : Color(.mintLembut),
                                in: .circle)
                        Text(indra.namaPendek)
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(malam ? Color(.teksMalam) : Color(.teksKedua))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
        }
    }
}

private struct KartuKolam: View {
    @Environment(RuangTeduh.self) private var ruang
    let buka: (TujuanBeranda) -> Void

    var body: some View {
        RangkaKartuBeranda(
            judul: Text(Aktivitas.getaranTenang.nama), keterangan: Text("Nggak perlu ikut ritme napas.")
        ) {
            HStack(spacing: 10) {
                Image(.ikonWatch).resizable().frame(width: 24, height: 24).accessibilityHidden(true)
                Text(
                    ruang.jamTerpasang ? "Apple Watch-mu tersambung" : "Buka Teduh di Apple Watch-mu"
                )
                .font(.subheadline.weight(.medium))
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .foregroundStyle(Color(.diAtasLangit))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(minHeight: 46)
            .background(Color(.langitJurnal), in: .rect(cornerRadius: 18))
        } aksi: {
            Button("Mulai di Watch") { buka(.latihan(.getaranTenang)) }.buttonStyle(.utamaBeranda)
            TombolPilihLain { buka(.pilihLain) }
        }
    }
}

private struct KartuTeras: View {
    @Environment(\.diKartuMalam) private var malam
    let waktu: WaktuAdegan
    let buka: (TujuanBeranda) -> Void
    @State private var pilihan: Suara?

    /// Suara pertama sama dengan yang terlihat di adegannya.
    private var suara: Suara { pilihan ?? (waktu == .pagi || waktu == .malam ? .hujan : .daun) }

    var body: some View {
        RangkaKartuBeranda(
            judul: Text(suara.nama),
            keterangan: Text("Berhenti sendiri setelah \(Int(PemutarSuara.durasiAwal / 60)) menit.")
        ) {
            HStack(spacing: 8) {
                ForEach([Suara.hujan, .ombak, .daun]) { satu in
                    let terpilih = satu == suara
                    Button {
                        withAnimation(.pilih) { pilihan = satu }
                    } label: {
                        Text(satu.namaPendek)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(
                                terpilih
                                    ? Color(.diAtasLavender)
                                    : malam ? Color(.diAtasTinta) : Color(.teksUtama)
                            )
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(terpilih ? Color(.lavender) : .clear, in: .capsule)
                            .overlay {
                                Capsule().strokeBorder(
                                    terpilih
                                        ? Color(.violet) : malam ? Color(.garisMalam) : Color(.garisTombol),
                                    lineWidth: terpilih ? 2 : 1)
                            }
                            .contentShape(.capsule)
                    }
                    .buttonStyle(.tekan)
                    .accessibilityAddTraits(terpilih ? .isSelected : [])
                }
            }
            .sensoryFeedback(.selection, trigger: pilihan)
        } aksi: {
            Button {
                buka(.suara(suara))
            } label: {
                LabelPil(judul: "Putar", gambar: .ikonPlay)
            }
            .buttonStyle(.utamaBeranda)
            TombolPilihLain { buka(.pilihLain) }
        }
    }
}

private struct KartuMeja: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.diKartuMalam) private var malam
    let waktu: WaktuAdegan
    let buka: (TujuanBeranda) -> Void

    var body: some View {
        RangkaKartuBeranda(judul: Text(judul), keterangan: Text("Nggak disimpan, kecuali kamu mau.")) {
            Button {
                buka(.menulis)
            } label: {
                Text("Tulis di sini…")
                    .font(.body)
                    .foregroundStyle(malam ? Color(.teksMalam) : Color(.teksKedua))
                    .padding(.horizontal, 17)
                    .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                    .background(malam ? .clear : Color(.lembut), in: .rect(cornerRadius: 18))
                    .overlay {
                        RoundedRectangle(cornerRadius: 18)
                            .strokeBorder(malam ? Color(.garisMalam) : Color(.garisTombol))
                    }
                    .contentShape(.rect)
            }
            .buttonStyle(.tekan)
            // Tombol di bawahnya membuka layar yang sama dengan nama yang lebih jelas.
            .accessibilityHidden(true)
        } aksi: {
            Button("Mulai menulis") { buka(.menulis) }.buttonStyle(.utamaBeranda)
            TombolPilihLain { buka(.pilihLain) }
        }
    }

    private var judul: LocalizedStringResource {
        switch waktu {
        case .pagi: "Apa yang mau kamu siapkan?"
        case .siang, .sore:
            ruang.jawaban.situasi.contains(.kerjaan)
                ? "Kerjaan mana yang paling berat?" : "Apa yang lagi kamu pikirkan?"
        case .malam: "Apa yang masih kamu pikirkan?"
        }
    }
}

private struct KartuLuring: View {
    let buka: (TujuanBeranda) -> Void

    var body: some View {
        RangkaKartuBeranda(
            judul: Text(Aktivitas.amatiSekitar.nama),
            keterangan: Text("\(SesiSekitar.menit) menit. Siap dipakai tanpa internet.")
        ) {
        } aksi: {
            Button("Mulai") { buka(.latihan(.amatiSekitar)) }.buttonStyle(.utamaBeranda)
            TombolPilihLain { buka(.pilihLain) }
        }
    }
}

private struct KartuPertanyaanBeranda: View {
    @Environment(RuangTeduh.self) private var ruang
    let lanjut: () -> Void

    var body: some View {
        let jumlah = Jawaban.Pertanyaan.allCases.count
        let terjawab = ruang.jawaban.jumlahTerjawab
        RangkaKartuBeranda(
            judul: terjawab == 0
                ? Text("Jawab \(jumlah) pertanyaan") : Text("Tinggal \(jumlah - terjawab) pertanyaan lagi"),
            keterangan: Text("Habis itu, Teduh bisa kasih saran buatmu.")
        ) {
            BilahKemajuan(selesai: terjawab, jumlah: jumlah, sisa: Color(.garisKartu))
                .padding(.horizontal, 4)
        } aksi: {
            Button(terjawab == 0 ? "Mulai" : "Lanjutkan", action: lanjut).buttonStyle(.utamaBeranda)
        }
    }
}

private struct KartuBukaTitipan: View {
    let siap: [Titipan]
    let buka: (TujuanBeranda) -> Void

    var body: some View {
        if let pertama = siap.first {
            let menit = siap.map(\.menit).max() ?? Titipan.menitAwal
            RangkaKartuBeranda(
                judul: terlewat
                    ? Text("Yang jam \(pertama.buka.jam(di: .current)) tadi kelewat")
                    : Text("Waktunya buka titipan"),
                keterangan: terlewat
                    ? Text("Nggak apa-apa. Masih bisa dibuka sekarang.")
                    : Text("\(siap.count) khawatir, \(menit) menit saja.")
            ) {
                KertasTitipan(isi: pertama.isi, waktu: pertama.buka.hariDanJam(dari: .now))
            } aksi: {
                Button("Buka") { buka(.bukaTitipan) }.buttonStyle(.utamaBeranda)
                Button("Besok saja") { buka(.titipanBesok) }.buttonStyle(.keduaBeranda)
            }
        }
    }

    private var terlewat: Bool { siap.allSatisfy { $0.keadaan(pada: .now) == .terlewat } }
}

private struct KartuTitipLagi: View {
    let titipan: Titipan
    let buka: (TujuanBeranda) -> Void

    var body: some View {
        let jam = titipan.buka.jam(di: .current)
        RangkaKartuBeranda(
            judul: Text("Titip dulu ke stoples"),
            keterangan: Calendar.teduh.isDateInTomorrow(titipan.buka)
                ? Text("Kita buka besok, jam \(jam).") : Text("Kita buka jam \(jam).")
        ) {
            KertasTitipan(isi: titipan.isi, waktu: titipan.buka.hariDanJam(dari: .now))
        } aksi: {
            Button("Titip khawatir") { buka(.titipKhawatir) }.buttonStyle(.utamaBeranda)
            TombolPilihLain { buka(.pilihLain) }
        }
    }
}

private struct KartuBekalSiap: View {
    let bekal: Bekal
    let buka: (TujuanBeranda) -> Void

    var body: some View {
        RangkaKartuBeranda(judul: judul, keterangan: Text("Ini yang sudah kamu siapkan.")) {
            SusunBekal(bekal: bekal)
        } aksi: {
            Button("Pakai bekal") { buka(.bekal(bekal)) }.buttonStyle(.utamaBeranda)
            TombolPilihLain { buka(.pilihLain) }
        }
    }

    private var judul: Text {
        let jam = (bekal.pengingat?.acara ?? .now).jam(di: .current)
        return bekal.kalau == .presentasi ? Text("Presentasi jam \(jam)") : Text("Bekal untuk jam \(jam)")
    }
}
