import Charts
import SwiftUI
import TeduhCore

struct GrafikRentang: View {
    let hari: [RentangHari]
    let pola: PolaPribadi?
    let hariAjakan: Set<Date>

    private var tujuhHari: [Date] { Calendar.teduh.tujuhHari(sampai: .now) }

    private var skala: ClosedRange<Double> {
        let nilai =
            hari.flatMap { [$0.bawah, $0.atas] } + (pola.map { [Double($0.bawah), Double($0.atas)] } ?? [])
        return min(
            60, ((nilai.min() ?? 60) / 10).rounded(.down) * 10)...max(
                100, ((nilai.max() ?? 100) / 10).rounded(.up) * 10)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Chart {
                if let pola {
                    RectangleMark(yStart: .value("Bawah", pola.bawah), yEnd: .value("Atas", pola.atas))
                        .foregroundStyle(Color(.polaPribadi))
                        .cornerRadius(8)
                        .accessibilityLabel("Pola pribadimu")
                        .accessibilityValue("\(pola.bawah) sampai \(pola.atas) bpm")
                }
                ForEach(tujuhHari, id: \.self) { tanggal in
                    if let satu = hari.first(where: { $0.tanggal == tanggal }) {
                        let diajak = hariAjakan.contains(tanggal)
                        BarMark(
                            x: .value("Hari", tanggal, unit: .day), yStart: .value("Bawah", satu.bawah - 1),
                            yEnd: .value("Atas", satu.atas + 1), width: 14
                        )
                        .clipShape(.capsule)
                        .foregroundStyle(diajak ? Color(.violet) : Color(.batangDetak))
                        .accessibilityLabel(
                            Text(tanggal, format: .hariTanggal)
                        )
                        .accessibilityValue(
                            diajak
                                ? Text("\(Int(satu.bawah)) sampai \(Int(satu.atas)) bpm, ada ajakan")
                                : Text("\(Int(satu.bawah)) sampai \(Int(satu.atas)) bpm"))
                        if diajak {
                            // Lonceng, supaya hari dengan ajakan tidak hanya dibedakan oleh warna.
                            PointMark(
                                x: .value("Hari", tanggal, unit: .day), y: .value("Atas", satu.atas + 1)
                            )
                            .symbolSize(0)
                            .annotation(position: .top, spacing: 2) {
                                Image(.ikonBell).resizable().frame(width: 11, height: 11)
                                    .foregroundStyle(Color(.diAtasLavender))
                            }
                            .accessibilityHidden(true)
                        }
                    } else {
                        RuleMark(x: .value("Hari", tanggal, unit: .day))
                            .foregroundStyle(Color(.teksKedua).opacity(0.45))
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [3, 4]))
                            .accessibilityLabel(
                                Text(tanggal, format: .hariTanggal)
                            )
                            .accessibilityValue("Belum ada pengukuran")
                    }
                }
            }
            .chartXScale(
                domain: tujuhHari[0]...Calendar.teduh.hari(1, dari: tujuhHari[6])
            )
            .chartYScale(domain: skala)
            .chartYAxis {
                AxisMarks(position: .leading, values: sumbu) { _ in
                    AxisValueLabel().font(.caption2.weight(.medium)).foregroundStyle(Color(.teksKedua))
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated), centered: true)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color(.teksUtama))
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .frame(height: 140)
            SusunanAlir(jarak: 14, jarakBaris: 6) {
                if let pola {
                    TandaWarna(
                        warna: Color(.batangMembantu),
                        judul: Text("Pola pribadimu \(pola.rentang)"))
                } else {
                    Text("Pola pribadi belum tersedia.").font(.footnote).foregroundStyle(Color(.teksKedua))
                }
                if tujuhHari.contains(where: hariAjakan.contains) {
                    TandaWarna(warna: Color(.violet), judul: Text("Ada ajakan"))
                }
            }
            .accessibilityHidden(true)
        }
    }

    private var sumbu: [Double] {
        [skala.lowerBound, skala.upperBound] + (pola.map { [Double($0.bawah), Double($0.atas)] } ?? [80])
    }
}
