import SwiftUI
import TeduhCore

/// Ringkasan tujuh hari (R8), dari layar "Your week". Menghitung, tidak menilai.
struct MingguView: View {
    let momen: [Momen]
    let sekarang: Date
    var asal = AsalMomen.manual
    let mulai: (Aktivitas) -> Void

    /// 0 berarti minggu ini.
    @State private var geser = 0

    var body: some View {
        let kalender = Calendar.teduh
        let acuan = kalender.date(byAdding: .weekOfYear, value: geser, to: sekarang) ?? sekarang
        let ringkasan = RingkasanMinggu(
            momen: momen, mingguDari: acuan, sekarang: sekarang, asal: asal, kalender: kalender)

        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                KepalaMinggu(
                    awal: ringkasan.hari.first?.tanggal ?? acuan,
                    akhir: ringkasan.hari.last?.tanggal ?? acuan,
                    bisaMundur: geser > -kalender.mingguRiwayat(sekarang: sekarang),
                    bisaMaju: geser < 0,
                    geser: { geser += $0 }
                )
                KartuGrafikMinggu(hari: ringkasan.hari)
                AngkaMinggu(jumlahSesi: ringkasan.jumlahSesi, totalDurasi: ringkasan.totalDurasi)
                JudulBagian(judul: "Tanggapanmu")
                    .padding(.top, 6)
                TanggapanMinggu(aktivitas: ringkasan.aktivitas, mulai: mulai)
                CatatanJedaKecil()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .background(Color(.latarTeduh))
    }
}

private struct KepalaMinggu: View {
    let awal: Date
    let akhir: Date
    let bisaMundur: Bool
    let bisaMaju: Bool
    let geser: (Int) -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top) {
                judul.fixedSize()
                Spacer(minLength: 8)
                pemilih.fixedSize()
            }
            VStack(alignment: .leading, spacing: 8) {
                judul
                pemilih
            }
        }
        .padding(.leading, 8)
    }

    private var judul: some View {
        JudulLayar(judul: "Minggumu", keterangan: Text("Sedikit ruang untukmu."))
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
    let jumlahSesi: Int
    let totalDurasi: TimeInterval

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) { isi }
            VStack(spacing: 10) { isi }
        }
    }

    @ViewBuilder private var isi: some View {
        KartuAngka(
            angka: Text(jumlahSesi, format: .number), satuan: nil, keterangan: "Sesi jeda",
            gambar: Image(.ikonCalendar), gaya: .lavender)
        // Di bawah satu menit, tampilkan detik supaya tidak dibulatkan menjadi nol.
        KartuAngka(
            angka: Text(totalDurasi < 60 ? Int(totalDurasi) : Int(totalDurasi / 60), format: .number),
            satuan: totalDurasi > 0 && totalDurasi < 60 ? "dtk" : "mnt", keterangan: "Waktu untukmu",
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

private struct TanggapanMinggu: View {
    let aktivitas: [RingkasanMinggu.PerAktivitas]
    let mulai: (Aktivitas) -> Void

    var body: some View {
        VStack(spacing: 10) {
            ForEach(aktivitas) { satu in
                Button {
                    mulai(satu.aktivitas)
                } label: {
                    BarisBergambar(aktivitas: satu.aktivitas, keterangan: keterangan(satu))
                }
                .buttonStyle(.plain)
                .accessibilityHint("Memulai latihan")
            }
        }
    }

    private func keterangan(_ satu: RingkasanMinggu.PerAktivitas) -> [Text] {
        guard satu.sesi > 0 else { return [Text("Belum ada sesi")] }
        let jumlah =
            satu.dilewati > 0
            ? Text("\(satu.sesi) sesi, \(satu.dilewati) dilewati") : Text("\(satu.sesi) sesi")
        return [
            jumlah,
            satu.tanggapan > 0
                ? Text("\(satu.membantu) dari \(satu.tanggapan) tanggapan membantu")
                : Text("Belum ada tanggapan"),
        ]
    }
}
