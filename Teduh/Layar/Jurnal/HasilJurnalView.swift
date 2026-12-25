import SwiftUI
import TeduhCore

struct HasilJurnalView: View {
    let sesi: SesiTerarah
    let tanggal: Date
    let kembali: () -> Void
    let jadikanBekal: () -> Void
    /// `nil` bila tidak ada khawatir yang tersisa.
    let titip: (() -> Void)?
    let simpan: () -> Void
    let buang: () -> Void

    var body: some View {
        LayarSesi(
            judul: "Hasilnya", warna: Color(.langitJurnal), tinggiWarna: 420, bawahTergulir: true,
            tutup: kembali
        ) {
        } isi: {
            VStack(alignment: .leading, spacing: 12) {
                HalamanJurnal {
                    Text(tanggal, format: .hariTanggal).gayaKeterangan()
                    ForEach(Array(sesi.hasil.enumerated()), id: \.element.jenis) { nomor, satu in
                        if nomor > 0 { Rectangle().fill(Color(.garisGrafik)).frame(height: 1) }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(satu.judul)
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(satu.jenis.warna)
                            Text(satu.isi)
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Color(.teksUtama))
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                JudulBagian(judul: "Mau dilanjutkan ke mana?").padding(.top, 8)
                LanjutanJurnal(judulTitip: "Titip sisanya", jadikanBekal: jadikanBekal, titip: titip)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(alignment: .top) { LingkaranSamar().offset(y: -56) }
            Spacer(minLength: 0)
        } bawah: {
            BarisInfo(gambar: .ikonEye, teks: Text("Nggak ada AI yang membaca jurnal ini."))
                .padding(.horizontal, 8)
            Button("Simpan di iPhone", action: simpan).buttonStyle(.pilTinta)
            Button("Selesai tanpa menyimpan", action: buang).buttonStyle(.pilGaris)
        }
    }
}

/// Selembar kertas tempat isi jurnal dibaca.
struct HalamanJurnal<Isi: View>: View {
    @ViewBuilder let isi: Isi

    var body: some View {
        VStack(alignment: .leading, spacing: 14) { isi }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(22)
            .kartu(radius: Ukuran.radiusBesar, warna: Color(.latarTeduh), garis: Color(.garisGrafik))
    }
}

struct LanjutanJurnal: View {
    let judulTitip: LocalizedStringResource
    let jadikanBekal: () -> Void
    let titip: (() -> Void)?

    var body: some View {
        PasanganPil {
            Button(action: jadikanBekal) { LabelPil(judul: "Jadikan bekal", gambar: .ikonRantang) }
            if let titip {
                Button(action: titip) { LabelPil(judul: judulTitip, gambar: .ikonJar) }
            }
        }
        .buttonStyle(.pilLavender)
    }
}

extension SesiTerarah {
    enum JenisHasil {
        case khawatir, dibiarkan, kecil

        var warna: Color {
            switch self {
            case .khawatir: Color(.diAtasLavender)
            case .dibiarkan: Color(.diAtasLangit)
            case .kecil: Color(.diAtasMint)
            }
        }
    }

    struct Hasil {
        let jenis: JenisHasil
        let judul: String
        let isi: String
    }

    /// Bagian yang tidak diisi tidak ditampilkan.
    var hasil: [Hasil] {
        [
            Hasil(
                jenis: .khawatir, judul: String(localized: "Yang bikin khawatir"), isi: gabung(bisaDikerjakan)
            ),
            Hasil(
                jenis: .dibiarkan, judul: String(localized: "Boleh dibiarkan dulu"),
                isi: gabung(diLuarKendali)),
            Hasil(
                jenis: .kecil,
                judul: langkah.map { String(localized: "Satu hal kecil, \($0.kapan.dalamKalimat)") } ?? "",
                isi: langkah?.isi ?? ""),
        ]
        .filter { !$0.isi.isEmpty }
    }

    /// Bentuk yang disimpan, sama dengan jurnal lain.
    var bagian: [Jurnal.Bagian] { hasil.map { Jurnal.Bagian(pertanyaan: $0.judul, jawaban: $0.isi) } }

    private func gabung(_ kalimat: [Kalimat]) -> String { kalimat.map(\.isi).joined(separator: "\n") }
}
