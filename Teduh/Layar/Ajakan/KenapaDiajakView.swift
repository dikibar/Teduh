import SwiftUI
import TeduhCore

/// Dibuka dari notifikasi. Angkanya langsung terlihat karena pengguna baru saja membukanya, lengkap dengan waktu ukur.
struct KenapaDiajakView: View {
    @Environment(RuangTeduh.self) private var ruang
    let ajakan: Ajakan
    var sekarang = Date.now
    let tutup: () -> Void
    let mulai: (Aktivitas) -> Void
    let pilihLain: () -> Void
    @State private var menjeda = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TombolBulat(judul: "Tutup", gambar: Image(.ikonX), aksi: tutup)
                Text("Kenapa diajak?")
                    .font(.title3.bold())
                    .foregroundStyle(Color(.teksUtama))
                    .frame(maxWidth: .infinity)
                    .accessibilityAddTraits(.isHeader)
                Color.clear.frame(width: 52, height: 52)
            }
            .padding(.horizontal, 20)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    KartuPengukuran(ajakan: ajakan, terdahulu: terdahulu)
                    penjelasan
                        .font(.subheadline)
                        .foregroundStyle(Color(.teksKedua))
                    Button {
                        mulai(ajakan.aktivitas)
                    } label: {
                        BarisBergambar(
                            aktivitas: ajakan.aktivitas, keterangan: ajakan.aktivitas.keterangan(ruang))
                    }
                    .buttonStyle(.plain)
                    .accessibilityHidden(true)
                }
                .padding(20)
            }
            VStack(spacing: 8) {
                Button {
                    mulai(ajakan.aktivitas)
                } label: {
                    LabelPil(judul: "Mulai \(String(localized: ajakan.aktivitas.nama))", gambar: .ikonPlay)
                }
                .buttonStyle(.pilTinta)
                Button("Pilih yang lain", action: pilihLain).buttonStyle(.pilGaris)
                Button("Jeda ajakan") { menjeda = true }.buttonStyle(.pilTenang)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .background(Color(.latarTeduh))
        .sheet(isPresented: $menjeda) { JedaAjakanView() }
    }

    private var terdahulu: Bool { ajakan.terdahulu(pada: sekarang) }

    private var penjelasan: Text {
        if ajakan.pola == nil {
            Text(
                "Teduh masih mengenal polamu saat diam, jadi belum bisa membandingkan. Latihannya tetap bisa kamu mulai."
            )
        } else if terdahulu {
            Text("Belum ada angka yang lebih baru, jadi ini mungkin sudah beda dengan keadaanmu sekarang.")
        } else {
            Text(
                "Detakmu lebih tinggi dari biasanya saat diam. Penyebabnya bisa macam-macam dan Teduh tidak tahu pastinya. Ini bukan diagnosis."
            )
        }
    }
}

private struct KartuPengukuran: View {
    @ScaledMetric(relativeTo: .largeTitle) private var ukuranAngka = 62.0
    let ajakan: Ajakan
    let terdahulu: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(ajakan.bpm, format: .number)
                    .font(.system(size: min(ukuranAngka, 96), weight: .bold))
                    .foregroundStyle(terdahulu ? Color(.teksKedua) : Color(.teksUtama))
                Text("bpm").font(.title2).foregroundStyle(Color(.teksKedua))
            }
            .accessibilityElement(children: .combine)
            Text(terdahulu ? "Pengukuran terdahulu, pukul \(jam)" : "Diukur pukul \(jam)")
                .font(.callout.weight(.semibold))
                .foregroundStyle(terdahulu ? Color(.diAtasMentega) : Color(.teksUtama))
            GarisPola(bpm: ajakan.bpm, pola: ajakan.pola, terdahulu: terdahulu)
                .padding(.vertical, 14)
            Group {
                if let pola = ajakan.pola {
                    Text("Biasanya saat diam \(pola.bawah)–\(pola.atas) bpm.")
                } else {
                    Text("Pola pribadi belum tersedia.")
                }
            }
            .font(.subheadline)
            .foregroundStyle(Color(.teksKedua))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .kartu(radius: 26)
    }

    private var jam: String { ajakan.waktuUkur.jam(di: .current) }
}

/// Letak angka terhadap pola pribadi. Skala tetap 60–100, melebar hanya bila angkanya di luar itu.
private struct GarisPola: View {
    let bpm: Int
    let pola: PolaPribadi?
    let terdahulu: Bool

    private var skala: ClosedRange<Double> {
        Double(min(60, (pola?.bawah ?? 60) - 4, bpm - 4))...Double(max(100, (pola?.atas ?? 100) + 4, bpm + 4))
    }

    var body: some View {
        GeometryReader { ruang in
            let x = { (nilai: Int) in
                (Double(nilai) - skala.lowerBound) / (skala.upperBound - skala.lowerBound) * ruang.size.width
            }
            ZStack(alignment: .topLeading) {
                Capsule().strokeBorder(Color(.garisGrafik)).frame(height: 14)
                if let pola {
                    Capsule().fill(Color(.batangMembantu))
                        .frame(width: max(14, x(pola.atas) - x(pola.bawah)), height: 14)
                        .offset(x: x(pola.bawah))
                    label(
                        "\(pola.bawah)–\(pola.atas)", Color(.diAtasMint),
                        di: (x(pola.bawah) + x(pola.atas)) / 2)
                } else {
                    Capsule().fill(Color(.kosong))
                        .strokeBorder(Color(.garisPutus), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                        .frame(width: ruang.size.width * 0.3, height: 14)
                        .offset(x: ruang.size.width * 0.2)
                }
                Circle().fill(terdahulu ? Color(.garisTombol) : Color(.violet))
                    .strokeBorder(Color(.kartuTeduh), lineWidth: 3)
                    .frame(width: 24, height: 24)
                    .position(x: x(bpm), y: 7)
                label("\(bpm)", terdahulu ? Color(.teksKedua) : Color(.diAtasLavender), di: x(bpm))
            }
        }
        .frame(height: 40)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        // Isinya sudah tertulis di atas dan di bawah garis.
        .accessibilityHidden(true)
    }

    private func label(_ teks: String, _ warna: Color, di x: CGFloat) -> some View {
        Text(verbatim: teks).font(.footnote.weight(.semibold)).foregroundStyle(warna).fixedSize().position(
            x: x, y: 32)
    }
}
