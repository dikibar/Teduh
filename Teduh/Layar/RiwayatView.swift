import SwiftUI
import TeduhCore

/// Semua momen dalam riwayat, dikelompokkan menurut tanggal kejadian.
struct RiwayatView: View {
    let momen: [Momen]

    private var hari: [[Momen]] {
        let kalender = Calendar.teduh
        return Dictionary(grouping: momen, by: { kalender.tanggal($0) }).values
            .map { $0.sorted { $0.waktu > $1.waktu } }
            .sorted { ($0.first?.waktu ?? .distantPast) > ($1.first?.waktu ?? .distantPast) }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                ForEach(hari, id: \.first?.id) { satu in
                    if let pertama = satu.first {
                        Text(pertama.waktu, format: format(pertama.zonaWaktu))
                            .font(.headline)
                            .foregroundStyle(Color(.teksKedua))
                            .accessibilityAddTraits(.isHeader)
                            .padding(.leading, 4)
                            .padding(.top, 8)
                    }
                    DaftarMomen(momen: satu)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .background(Color(.latarTeduh))
        .navigationTitle("Riwayat")
        .toolbarVisibility(.visible, for: .navigationBar)
    }

    private func format(_ zona: TimeZone) -> Date.FormatStyle {
        var gaya = Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide)
        gaya.timeZone = zona
        return gaya
    }
}
