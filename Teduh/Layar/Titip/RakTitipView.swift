import SwiftUI
import TeduhCore

/// Rak dengan stoples di atasnya, dipakai semua layar titip yang tidak meminta pengguna menulis.
private struct PanggungRak: View {
    /// Kertas masuk ke stoples satu kali.
    var kertasMasuk = false
    var berdua = false

    var body: some View {
        PanggungAdegan(adegan: .rak) {
            bayangan(lebar: berdua ? 124 : 160).offset(x: berdua ? 49 : 76, y: 438)
            TokohHidup(tokoh: .titip, lebar: berdua ? 186 : 240)
                .offset(x: berdua ? 18 : 36, y: berdua ? 289 : 244)
            if berdua {
                bayangan(lebar: 66).offset(x: 214, y: 438)
                Image(.stoples).resizable().frame(width: 126, height: 115).offset(x: 196, y: 340)
            }
            if kertasMasuk {
                GambarGerak(lukisan: Suasana.kertas.lukisan, cara: .sekali, tepi: 90)
                    .frame(width: 284, height: 220)
                    .offset(x: 42, y: 80)
            }
        }
        .accessibilityHidden(true)
    }

    private func bayangan(lebar: CGFloat) -> some View {
        BayanganTokoh(
            warna: .black.opacity(0.35), ukuran: CGSize(width: lebar, height: 10), kabur: 5)
    }
}

struct AwalTitipView: View {
    let adaTitipan: Bool
    let tutup: () -> Void
    let titip: () -> Void
    let lihat: () -> Void

    var body: some View {
        LayarAdegan(kepala: "Titip khawatir", silang: false, tutup: tutup) {
            PanggungRak()
        } bawah: {
            KartuAdegan(
                judul: Text("Lagi kepikiran sesuatu?"),
                keterangan: Text("Titip dulu di sini. Nanti kamu buka lagi di jam yang kamu pilih.")
            ) {
                Button(action: titip) { LabelPil(judul: "Titip satu khawatir", gambar: .ikonPlus) }
                    .buttonStyle(.pilTinta)
                if adaTitipan {
                    Button("Lihat titipan", action: lihat).buttonStyle(.pilGaris)
                }
            }
        }
    }
}

struct SudahDititipView: View {
    let titipan: [Titipan]
    let tutup: () -> Void
    /// `nil` bila yang dititip hanya dipindahkan jamnya.
    let ambilLagi: (() -> Void)?

    var body: some View {
        LayarAdegan(tutup: tutup) {
            PanggungRak(kertasMasuk: true)
        } bawah: {
            KartuAdegan(judul: Text("Sudah dititip"), keterangan: titipan.first.map { Text($0.kapanDibuka) })
            {
                ForEach(titipan.prefix(2)) { satu in
                    KertasTitipan(isi: satu.isi, waktu: satu.buka.hariDanJam(dari: .now))
                }
                Button("Selesai", action: tutup).buttonStyle(.pilTinta)
            }
            if let ambilLagi {
                Button("Ambil lagi", action: ambilLagi).buttonStyle(.pilTerang)
            }
        }
        .sensoryFeedback(.success, trigger: titipan) { _, _ in true }
    }
}

struct DaftarTitipanView: View {
    let titipan: [Titipan]
    let kembali: () -> Void
    let tambah: () -> Void
    let pilih: (Titipan) -> Void
    @State private var hari = HariTitipan.hariIni

    /// Titipan yang terlewat ikut "hari ini", karena masih menunggu dibuka.
    private enum HariTitipan: CaseIterable {
        case hariIni, besok, nanti

        init(_ buka: Date, pada kini: Date) {
            let kalender = Calendar.teduh
            let besok = kalender.hari(1, dari: kalender.startOfDay(for: kini))
            self = buka < besok ? .hariIni : buka < kalender.hari(1, dari: besok) ? .besok : .nanti
        }

        func nama(_ jumlah: Int) -> LocalizedStringResource {
            switch self {
            case .hariIni: "Hari ini, \(jumlah)"
            case .besok: "Besok, \(jumlah)"
            case .nanti: "Nanti, \(jumlah)"
            }
        }
    }

    private var perHari: [(hari: HariTitipan, isi: [Titipan])] {
        let kelompok = Dictionary(grouping: titipan) { HariTitipan($0.buka, pada: .now) }
        return HariTitipan.allCases.compactMap { satu in
            kelompok[satu].map { (satu, $0.sorted { $0.buka < $1.buka }) }
        }
    }

    var body: some View {
        let semua = perHari
        let tampil = semua.first { $0.hari == hari } ?? semua.first
        LayarAdegan(kepala: "Titipanmu", silang: false, tutup: kembali) {
            PanggungRak(berdua: true)
        } kanan: {
            TombolBulat(judul: "Titip satu khawatir", gambar: Image(.ikonPlus), aksi: tambah)
        } bawah: {
            KartuAdegan {
                SusunanAlir {
                    ForEach(semua, id: \.hari) { satu in
                        Kepingan(
                            judul: satu.hari.nama(satu.isi.count), terpilih: satu.hari == tampil?.hari
                        ) {
                            withAnimation(.pilih) { hari = satu.hari }
                        }
                    }
                }
                TinggiTergulir(batas: 278) {
                    VStack(spacing: 10) {
                        ForEach(Array((tampil?.isi ?? []).enumerated()), id: \.element.id) { nomor, satu in
                            Button {
                                pilih(satu)
                            } label: {
                                KertasTitipan(
                                    isi: satu.isi, waktu: satu.buka.hariDanJam(dari: .now),
                                    warna: nomor.isMultiple(of: 2) ? .mentega : .lavender)
                            }
                            .buttonStyle(.tekan)
                            .accessibilityHint("Membuka pilihan untuk menghapus")
                        }
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: hari)
    }
}

/// Setinggi isinya, lalu tergulir bila melewati batas.
private struct TinggiTergulir<Isi: View>: View {
    let batas: CGFloat
    @ViewBuilder let isi: Isi
    @State private var tinggi: CGFloat = 0

    var body: some View {
        ScrollView {
            isi.onGeometryChange(for: CGFloat.self, of: \.size.height) { tinggi = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(height: min(tinggi, batas))
    }
}

struct TutupStoplesView: View {
    let langkah: LangkahKecil?
    let tutup: () -> Void
    /// `nil` bila semuanya sudah dibahas.
    let titipSisanya: (() -> Void)?

    var body: some View {
        LayarAdegan(tutup: tutup) {
            PanggungRak()
        } bawah: {
            KartuAdegan(
                judul: Text("Waktunya tutup stoples"), keterangan: Text("Nggak harus beres semua hari ini.")
            ) {
                if let langkah {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Langkah kecilmu, \(langkah.kapan.dalamKalimat)")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color(.diAtasMint))
                        Text(langkah.isi)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Color(.teksUtama))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                    .background(Color(.mintLembut), in: .rect(cornerRadius: 20))
                    .accessibilityElement(children: .combine)
                }
                Button("Selesai", action: tutup).buttonStyle(.pilTinta)
                if let titipSisanya {
                    Button("Titip sisanya ke besok", action: titipSisanya).buttonStyle(.pilGaris)
                }
            }
        }
    }
}

struct TerlewatView: View {
    let titipan: [Titipan]
    let tutup: () -> Void
    let buka: () -> Void
    let pindah: () -> Void
    let hapus: () -> Void

    var body: some View {
        LayarAdegan(tutup: tutup) {
            PanggungRak()
        } bawah: {
            KartuAdegan(
                judul: Text(judul), keterangan: Text("Nggak apa-apa. Stoplesnya masih tertutup rapi.")
            ) {
                Button("Buka sekarang", action: buka).buttonStyle(.pilTinta)
                Button("Pindah ke besok, \(jam)", action: pindah).buttonStyle(.pilGaris)
                Button("Hapus titipan", action: hapus).buttonStyle(.pilHapus)
            }
        }
    }

    private var jam: String { titipan.first?.buka.jam(di: .current) ?? "" }

    private var judul: LocalizedStringResource {
        guard let buka = titipan.first?.buka else { return "Titipanmu kelewat" }
        let hariIni = Calendar.teduh.isDate(buka, inSameDayAs: .now)
        return hariIni ? "Yang jam \(jam) tadi kelewat" : "Yang \(buka.hariDanJam(dari: .now)) kelewat"
    }
}

struct HapusTitipanView: View {
    let jumlah: Int
    let tutup: () -> Void
    let hapus: () -> Void
    let batal: () -> Void

    var body: some View {
        LayarAdegan(tutup: tutup) {
            PanggungRak()
        } bawah: {
            KartuAdegan(
                judul: jumlah == 1 ? Text("Hapus titipan ini?") : Text("Hapus \(jumlah) titipan ini?"),
                keterangan: Text("Setelah dihapus, nggak bisa dikembalikan.")
            ) {
                Button("Hapus titipan", action: hapus).buttonStyle(.pilBahaya)
                Button("Batal", action: batal).buttonStyle(.pilGaris)
            }
        }
    }
}
