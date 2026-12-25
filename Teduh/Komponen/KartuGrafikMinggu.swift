import Charts
import SwiftUI
import TeduhCore

/// Bentuk "Energy check-ins" di Figma, berisi jumlah momen per hari.
struct KartuGrafikMinggu: View {
    let hari: [RingkasanMinggu.Hari]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Momen per hari")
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

private enum JenisBatang: CaseIterable, Identifiable {
    case aturNapas, amatiSekitar, ditandaiSaja

    var id: Self { self }

    var judul: LocalizedStringKey {
        switch self {
        case .aturNapas: "Napas"
        case .amatiSekitar: "Sekitar"
        case .ditandaiSaja: "Ditandai"
        }
    }

    var warna: Color {
        switch self {
        case .aturNapas: Color(.batangNapas)
        case .amatiSekitar: Color(.batangSekitar)
        case .ditandaiSaja: Color(.batangPenanda)
        }
    }

    var simbol: String {
        switch self {
        case .aturNapas: "wind"
        case .amatiSekitar: "viewfinder"
        case .ditandaiSaja: "bookmark.fill"
        }
    }

    func jumlah(_ hari: RingkasanMinggu.Hari) -> Int {
        switch self {
        case .aturNapas: hari.aturNapas
        case .amatiSekitar: hari.amatiSekitar
        case .ditandaiSaja: hari.ditandaiSaja
        }
    }
}

private struct KeteranganWarna: View {
    @Environment(\.accessibilityDifferentiateWithoutColor) private var tanpaWarna

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 11) { isi }
            VStack(alignment: .leading, spacing: 4) { isi }
        }
        .accessibilityHidden(true)
    }

    private var isi: some View {
        ForEach(JenisBatang.allCases) { jenis in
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

    private var puncak: Int { max(5, hari.map(\.jumlah).max() ?? 0) }

    var body: some View {
        Chart {
            ForEach(hari) { satu in
                if satu.jumlah == 0 {
                    // Tanda ini selalu lebih pendek dari satu momen, supaya tidak terbaca sebagai nilai.
                    BarMark(x: .value("Hari", satu.id, unit: .day), y: .value("Momen", 0), width: 30)
                        .annotation(position: .top, spacing: 0) { TandaKosong(belumTiba: satu.belumTiba) }
                        .accessibilityLabel(namaHari(satu))
                        .accessibilityValue(satu.belumTiba ? Text("Belum tiba") : Text("Belum ada momen"))
                } else {
                    BarMark(
                        x: .value("Hari", satu.id, unit: .day), y: .value("Momen", satu.jumlah), width: 30
                    )
                    .foregroundStyle(isian(satu))
                    .clipShape(.rect(cornerRadius: 11))
                    .accessibilityLabel(namaHari(satu))
                    .accessibilityValue(rincian(satu))
                    if tanpaWarna {
                        ForEach(ruas(satu)) { ruas in
                            PointMark(
                                x: .value("Hari", satu.id, unit: .day),
                                y: .value("Momen", Double(ruas.awal) + Double(ruas.jumlah) / 2)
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
                if let angka = nilai.as(Int.self), angka > 0 {
                    AxisValueLabel { Text(angka, format: .number) }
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

    /// Bagian satu batang untuk satu jenis, dihitung dari bawah.
    private struct Ruas: Identifiable {
        let id: JenisBatang
        let awal: Int
        let jumlah: Int
    }

    private func ruas(_ satu: RingkasanMinggu.Hari) -> [Ruas] {
        var awal = 0
        return JenisBatang.allCases.compactMap { jenis in
            let jumlah = jenis.jumlah(satu)
            guard jumlah > 0 else { return nil }
            defer { awal += jumlah }
            return Ruas(id: jenis, awal: awal, jumlah: jumlah)
        }
    }

    /// Satu batang utuh dengan batas warna tegas, supaya hanya ujung luarnya yang membulat seperti di Figma.
    private func isian(_ satu: RingkasanMinggu.Hari) -> LinearGradient {
        let total = Double(satu.jumlah)
        let titik = ruas(satu).flatMap { ruas in
            [
                Gradient.Stop(color: ruas.id.warna, location: Double(ruas.awal) / total),
                Gradient.Stop(
                    color: ruas.id.warna.mix(with: .white, by: 0.28),
                    location: Double(ruas.awal + ruas.jumlah) / total),
            ]
        }
        return LinearGradient(stops: titik, startPoint: .bottom, endPoint: .top)
    }

    private func rincian(_ satu: RingkasanMinggu.Hari) -> Text {
        ruas(satu).reduce(Text("\(satu.jumlah) momen")) {
            $0 + Text(verbatim: ", ") + Text($1.id.judul) + Text(verbatim: " \($1.jumlah)")
        }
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
