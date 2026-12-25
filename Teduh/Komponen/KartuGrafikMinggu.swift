import Charts
import SwiftUI
import TeduhCore

/// Menit berlatih per hari, diwarnai menurut tanggapan.
struct KartuGrafikMinggu: View {
    let hari: [RingkasanMinggu.Hari]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Menit berlatih")
                    .font(.title3.bold())
                    .foregroundStyle(Color(.teksUtama))
                    .accessibilityAddTraits(.isHeader)
                KeteranganWarna()
            }
            GrafikMinggu(hari: hari)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .kartu(radius: 24)
    }
}

extension RingkasanMinggu.Nilai {
    fileprivate var judul: LocalizedStringKey {
        switch self {
        case .membantu: "Membantu"
        case .biasa: "Biasa"
        case .kurang: "Kurang"
        case .belumDinilai: "Belum dinilai"
        }
    }

    fileprivate var warna: Color {
        switch self {
        case .membantu: Color(.batangMembantu)
        case .biasa: Color(.batangBiasa)
        case .kurang: Color(.batangKurang)
        case .belumDinilai: Color(.garisPutus)
        }
    }

    fileprivate var simbol: String {
        switch self {
        case .membantu: "hand.thumbsup.fill"
        case .biasa: "minus"
        case .kurang: "hand.thumbsdown.fill"
        case .belumDinilai: "questionmark"
        }
    }
}

private struct KeteranganWarna: View {
    @Environment(\.accessibilityDifferentiateWithoutColor) private var tanpaWarna

    var body: some View {
        SusunanAlir(jarak: 11, jarakBaris: 4) { isi }
            .accessibilityHidden(true)
    }

    private var isi: some View {
        ForEach(RingkasanMinggu.Nilai.allCases) { jenis in
            HStack(spacing: 6) {
                if tanpaWarna {
                    Image(systemName: jenis.simbol).font(.caption)
                }
                Circle().fill(jenis.warna).frame(width: 13, height: 13)
                Text(jenis.judul).font(.footnote.weight(.medium))
            }
            .foregroundStyle(Color(.teksKedua))
        }
    }
}

private struct GrafikMinggu: View {
    @Environment(\.accessibilityDifferentiateWithoutColor) private var tanpaWarna
    let hari: [RingkasanMinggu.Hari]

    /// Dalam menit.
    private var puncak: Double { max(5, (hari.map(\.total).max() ?? 0) / 60) }

    var body: some View {
        Chart {
            ForEach(hari) { satu in
                if satu.total == 0 {
                    // Tanda ini selalu lebih pendek dari satu menit, supaya tidak terbaca sebagai nilai.
                    BarMark(x: .value("Hari", satu.id, unit: .day), y: .value("Menit", 0), width: 30)
                        .annotation(position: .top, spacing: 0) { TandaKosong(belumTiba: satu.belumTiba) }
                        .accessibilityLabel(namaHari(satu))
                        .accessibilityValue(satu.belumTiba ? Text("Belum tiba") : Text("Belum ada latihan"))
                } else {
                    BarMark(
                        x: .value("Hari", satu.id, unit: .day), y: .value("Menit", satu.total / 60), width: 30
                    )
                    .foregroundStyle(isian(satu))
                    .clipShape(.rect(cornerRadius: 11))
                    .accessibilityLabel(namaHari(satu))
                    .accessibilityValue(rincian(satu))
                    if tanpaWarna {
                        ForEach(ruas(satu)) { ruas in
                            PointMark(
                                x: .value("Hari", satu.id, unit: .day),
                                y: .value("Menit", (ruas.awal + ruas.lama / 2) / 60)
                            )
                            .symbol {
                                Image(systemName: ruas.id.simbol).font(.caption2).foregroundStyle(.black)
                            }
                            .accessibilityHidden(true)
                        }
                    }
                }
            }
        }
        .chartYScale(domain: 0...puncak)
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 5)) { nilai in
                AxisGridLine().foregroundStyle(Color(.garisGrafik))
                if let angka = nilai.as(Double.self), angka > 0 {
                    AxisValueLabel { Text(angka, format: .number.precision(.fractionLength(0))) }
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color(.teksKedua))
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day)) { _ in
                AxisValueLabel(format: .dateTime.weekday(.abbreviated), centered: true)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(Color(.teksUtama))
            }
        }
        // Label sumbu mengikuti lebar kolom; nilai lengkapnya ada di VoiceOver dan daftar di bawah.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .frame(height: 140)
    }

    private func namaHari(_ satu: RingkasanMinggu.Hari) -> Text {
        Text(satu.tanggal, format: .dateTime.weekday(.wide).day().month(.wide))
    }

    /// Bagian satu batang untuk satu tanggapan, dihitung dari bawah, dalam detik.
    private struct Ruas: Identifiable {
        let id: RingkasanMinggu.Nilai
        let awal: Double
        let lama: Double
    }

    private func ruas(_ satu: RingkasanMinggu.Hari) -> [Ruas] {
        var awal = 0.0
        return RingkasanMinggu.Nilai.allCases.compactMap { nilai in
            guard let lama = satu.durasi[nilai], lama > 0 else { return nil }
            defer { awal += lama }
            return Ruas(id: nilai, awal: awal, lama: lama)
        }
    }

    /// Satu batang utuh dengan batas warna tegas, supaya hanya ujung luarnya yang membulat seperti di Figma.
    private func isian(_ satu: RingkasanMinggu.Hari) -> LinearGradient {
        let titik = ruas(satu).flatMap { ruas in
            [
                Gradient.Stop(color: ruas.id.warna, location: ruas.awal / satu.total),
                Gradient.Stop(
                    color: ruas.id.warna.mix(with: .white, by: 0.28),
                    location: (ruas.awal + ruas.lama) / satu.total),
            ]
        }
        return LinearGradient(stops: titik, startPoint: .bottom, endPoint: .top)
    }

    private func rincian(_ satu: RingkasanMinggu.Hari) -> Text {
        ruas(satu).reduce(Text(lama(satu.total))) {
            $0 + Text(verbatim: ", ") + Text($1.id.judul) + Text(verbatim: " \(lama($1.lama))")
        }
    }

    private func lama(_ detik: Double) -> String {
        Duration.seconds(detik.rounded()).formatted(.units(allowed: [.minutes, .seconds], width: .wide))
    }
}

/// Garis tipis: hari sudah lewat tanpa catatan. Kotak putus-putus: hari belum tiba.
private struct TandaKosong: View {
    let belumTiba: Bool

    var body: some View {
        if belumTiba {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color(.kosong))
                .strokeBorder(Color(.garisPutus), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                .frame(width: 30, height: 13)
        } else {
            Capsule().fill(Color(.garisPutus)).frame(width: 30, height: 4)
        }
    }
}
