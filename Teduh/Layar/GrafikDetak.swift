import Charts
import SwiftUI
import TeduhCore

/// Titik saja, tanpa garis penghubung: di antara dua sampel tidak ada yang diketahui (R4).
struct GrafikDetak: View {
    let penanda: Date
    let zona: TimeZone
    let sampel: [SampelDetak]

    private var adaSampelDiPenanda: Bool {
        sampel.contains { abs($0.waktu.timeIntervalSince(penanda)) < JendelaTinjauan.dekat }
    }

    /// Rentang minimal 40 bpm, supaya selisih kecil tidak tampak dramatis.
    private var skalaDetak: ClosedRange<Double> {
        let nilai = sampel.map(\.bpm)
        let bawah = (((nilai.min() ?? 60) - 10) / 10).rounded(.down) * 10
        let atas = (((nilai.max() ?? 100) + 10) / 10).rounded(.up) * 10
        return bawah...max(atas, bawah + 40)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Detak jantung, bpm")
                .font(.subheadline)
                .foregroundStyle(Color(.teksKedua))
                .padding(.bottom, 8)
            Chart {
                RuleMark(x: .value("Penanda", penanda))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                    .foregroundStyle(Color(.teksKedua))
                    .annotation(position: .top) {
                        Text("Ditandai").font(.caption).foregroundStyle(Color(.teksKedua))
                    }
                    .accessibilityLabel("Waktu ditandai")
                ForEach(sampel, id: \.waktu) { satu in
                    PointMark(x: .value("Waktu", satu.waktu), y: .value("Detak", satu.bpm))
                        .symbolSize(90)
                        .foregroundStyle(Color(.titikDetak))
                        .accessibilityLabel(satu.waktu.jam(di: zona))
                        .accessibilityValue("\(Int(satu.bpm.rounded())) detak per menit")
                }
            }
            .chartXScale(
                domain: penanda.addingTimeInterval(
                    -JendelaTinjauan.jarak)...penanda.addingTimeInterval(JendelaTinjauan.jarak)
            )
            .chartYScale(domain: skalaDetak)
            .chartYAxis { AxisMarks(values: .automatic(desiredCount: 4)) }
            .chartXAxis {
                AxisMarks(
                    values: [-JendelaTinjauan.jarak, 0, JendelaTinjauan.jarak].map(penanda.addingTimeInterval)
                ) {
                    nilai in
                    AxisGridLine()
                    AxisValueLabel(
                        anchor: nilai.index == 0 ? .topLeading : nilai.index == 2 ? .topTrailing : .top
                    ) {
                        if let waktu = nilai.as(Date.self) { Text(waktu.jam(di: zona)) }
                    }
                }
            }
            .frame(height: 190)
            ForEach(sampel, id: \.waktu) { satu in
                LabeledContent {
                    Text("\(Int(satu.bpm.rounded())) bpm").monospacedDigit().foregroundStyle(
                        Color(.teksKedua))
                } label: {
                    Text("Diukur \(satu.waktu.jam(di: zona))")
                }
                .font(.subheadline)
            }
            if !adaSampelDiPenanda {
                Text("Tidak ada sampel tepat pada waktu yang kamu tandai.")
                    .font(.subheadline)
                    .foregroundStyle(Color(.teksKedua))
            }
        }
        .padding(.vertical, 4)
    }
}
