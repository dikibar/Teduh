import SwiftUI
import TeduhCore

enum TujuanTinjauan: Hashable {
    case dataDetak, riwayat
}

/// Ringkasan tujuh hari (R8). Menghitung, tidak menilai.
struct TinjauanView: View {
    @Environment(RuangTeduh.self) private var ruang
    let sekarang: Date
    /// 0 berarti minggu ini.
    @State private var geser = 0

    var body: some View {
        NavigationStack {
            let kalender = Calendar.teduh
            let acuan = kalender.date(byAdding: .weekOfYear, value: geser, to: sekarang) ?? sekarang
            let ringkasan = RingkasanMinggu(
                momen: ruang.momen, mingguDari: acuan, sekarang: sekarang, asal: ruang.asal,
                kalender: kalender)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    KepalaMinggu(
                        mundur: -geser, awal: ringkasan.hari.first?.tanggal ?? acuan,
                        akhir: ringkasan.hari.last?.tanggal ?? acuan,
                        bisaMundur: geser > -kalender.mingguRiwayat(sekarang: sekarang), bisaMaju: geser < 0,
                        geser: { geser += $0 })
                    KartuGrafikMinggu(hari: ringkasan.hari)
                    AngkaMinggu(latihanSelesai: ringkasan.latihanSelesai, totalDurasi: ringkasan.totalDurasi)
                    if let tawaran = ruang.tawaran {
                        KartuTawaran(aktivitas: tawaran.aktivitas, kali: tawaran.kali) {
                            ruang.seringkan(tawaran.aktivitas)
                        } tolak: {
                            ruang.tolakTawaran(tawaran.aktivitas, kali: tawaran.kali)
                        }
                    }
                    NavigationLink(value: TujuanTinjauan.dataDetak) {
                        BarisLencana(
                            gambar: .ikonPulse, judul: Text("Data detak jantung"),
                            keterangan: keteranganAjakan(ringkasan)
                        ) { Panah() }
                    }
                    .buttonStyle(.plain)
                    if !ruang.momen.isEmpty {
                        NavigationLink(value: TujuanTinjauan.riwayat) {
                            BarisLencana(
                                gambar: .ikonClock, gaya: .aprikot, judul: Text("Riwayat"),
                                keterangan: Text("Semua latihan dan momen dalam 30 hari")
                            ) { Panah() }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
            }
            .background(Color(.latarTeduh))
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: TujuanTinjauan.self) { tujuan in
                switch tujuan {
                case .dataDetak: DataDetakView()
                case .riwayat: RiwayatView(momen: ruang.momen)
                }
            }
            .navigationDestination(for: Momen.self) { MemuatDetail(momen: $0) }
        }
    }

    private func keteranganAjakan(_ ringkasan: RingkasanMinggu) -> Text {
        guard let awal = ringkasan.hari.first?.tanggal else { return Text(verbatim: "") }
        let akhir = Calendar.teduh.hari(7, dari: awal)
        let jumlah = ruang.ajakan.count { $0.waktu >= awal && $0.waktu < akhir }
        if geser == 0 {
            return jumlah == 0 ? Text("Tidak ada ajakan minggu ini") : Text("\(jumlah) ajakan minggu ini")
        }
        return jumlah == 0 ? Text("Tidak ada ajakan di minggu itu") : Text("\(jumlah) ajakan di minggu itu")
    }
}

private struct KepalaMinggu: View {
    /// Berapa minggu ke belakang.
    let mundur: Int
    let awal: Date
    let akhir: Date
    let bisaMundur: Bool
    let bisaMaju: Bool
    let geser: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    judul.fixedSize()
                    Spacer(minLength: 8)
                    pemilih.fixedSize()
                }
                VStack(alignment: .leading, spacing: 8) {
                    judul
                    pemilih
                }
            }
            Text("Dari iPhone dan Apple Watch").font(.subheadline).foregroundStyle(Color(.teksKedua))
        }
        .padding(.leading, 8)
    }

    private var judul: some View {
        Text(mundur == 0 ? "Minggu ini" : mundur == 1 ? "Minggu lalu" : "\(mundur) minggu lalu")
            .font(.title.bold())
            .foregroundStyle(Color(.teksUtama))
            .accessibilityAddTraits(.isHeader)
    }

    private var pemilih: some View {
        PemilihMinggu(awal: awal, akhir: akhir, bisaMundur: bisaMundur, bisaMaju: bisaMaju, geser: geser)
    }
}

private struct PemilihMinggu: View {
    let awal: Date
    let akhir: Date
    let bisaMundur: Bool
    let bisaMaju: Bool
    let geser: (Int) -> Void

    var body: some View {
        HStack(spacing: 0) {
            panah(.ikonChevronLeft, "Minggu sebelumnya", aktif: bisaMundur) { geser(-1) }
            Text((awal..<akhir).formatted(.interval.day().month(.abbreviated)))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color(.teksUtama))
            panah(.ikonChevronRight, "Minggu berikutnya", aktif: bisaMaju) { geser(1) }
        }
        .background(Color(.lembut), in: .rect(cornerRadius: 22))
    }

    private func panah(
        _ gambar: ImageResource, _ judul: LocalizedStringKey, aktif: Bool, aksi: @escaping () -> Void
    ) -> some View {
        Button(action: aksi) {
            Image(gambar)
                .resizable()
                .frame(width: 20, height: 20)
                .foregroundStyle(aktif ? Color(.teksUtama) : Color(.garisPutus))
                .frame(width: 44, height: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!aktif)
        .accessibilityLabel(judul)
    }
}

private struct AngkaMinggu: View {
    let latihanSelesai: Int
    let totalDurasi: TimeInterval

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) { isi }
            VStack(spacing: 10) { isi }
        }
    }

    @ViewBuilder private var isi: some View {
        KartuAngka(
            angka: Text(latihanSelesai, format: .number), satuan: nil, keterangan: "Latihan selesai",
            gambar: Image(.ikonCalendar), gaya: .lavender)
        // Di bawah satu menit, tampilkan detik supaya tidak dibulatkan menjadi nol.
        KartuAngka(
            angka: Text(totalDurasi < 60 ? Int(totalDurasi) : Int(totalDurasi / 60), format: .number),
            satuan: totalDurasi > 0 && totalDurasi < 60 ? "dtk" : "mnt", keterangan: "Waktu berlatih",
            gambar: Image(.ikonClock), gaya: .aprikot)
    }
}

private struct KartuAngka: View {
    let angka: Text
    let satuan: LocalizedStringKey?
    let keterangan: LocalizedStringKey
    let gambar: Image
    let gaya: Lencana.Gaya

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    angka.font(.largeTitle.bold()).monospacedDigit()
                    if let satuan {
                        Text(satuan).font(.title3.bold())
                    }
                }
                .foregroundStyle(Color(.teksUtama))
                Spacer(minLength: 4)
                Lencana(gambar: gambar, gaya: gaya)
            }
            Text(keterangan)
                .font(.subheadline)
                .foregroundStyle(Color(.teksKedua))
        }
        .padding(.leading, 18)
        .padding(.trailing, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kartu()
        .accessibilityElement(children: .combine)
    }
}

private struct KartuTawaran: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let aktivitas: Aktivitas
    let kali: Int
    let terima: () -> Void
    let tolak: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 18) {
                if !ukuranTeks.isAccessibilitySize {
                    Image(aktivitas.tokoh)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 58, height: 54)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(String(localized: aktivitas.nama)) sudah membantumu \(kali) kali")
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(Color(.teksUtama))
                    Text("Mau lebih sering disarankan?")
                        .font(.subheadline)
                        .foregroundStyle(Color(.diAtasMint))
                }
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { tombol }
                VStack(spacing: 8) { tombol }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color(.mintLembut), in: .rect(cornerRadius: 26))
        .overlay { RoundedRectangle(cornerRadius: 26).strokeBorder(Color(.garisKartu)) }
    }

    @ViewBuilder private var tombol: some View {
        Button("Ya, boleh", action: terima).buttonStyle(.pilTinta)
        Button("Jangan dulu", action: tolak).buttonStyle(.pilGaris)
    }
}

/// Mengambil sampel di sekitar momen dari Apple Health, hanya bila pengguna sudah menyalakannya.
private struct MemuatDetail: View {
    @Environment(RuangTeduh.self) private var ruang
    let momen: Momen
    @State private var detak = KeadaanDetak.memuat

    var body: some View {
        DetailMomenView(momen: momen, detak: detak) { Task { await muat() } }
            .toolbarVisibility(.visible, for: .navigationBar)
            .task { await muat() }
    }

    private func muat() async {
        guard ruang.pengaturanAjakan.detak else {
            detak = .mati
            return
        }
        guard let rentang = JendelaTinjauan.rentang(untuk: momen.waktu, sekarang: .now)
        else {
            detak = .kosong
            return
        }
        detak = .memuat
        do {
            let sampel = try await PembacaHealthKit().sampel(dalam: rentang)
            detak = sampel.isEmpty ? .kosong : .ada(sampel)
        } catch {
            detak = .gagal
        }
    }
}
