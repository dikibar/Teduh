import SwiftUI
import TeduhCore

extension Date {
    /// Contoh: "Hari ini, 17.00", "Besok, 09.00", atau "Senin, 26 Oktober, 09.00".
    func hariDanJam(dari kini: Date) -> String {
        let kalender = Calendar.teduh
        let jam = jam(di: .current)
        if kalender.isDate(self, inSameDayAs: kini) { return String(localized: "Hari ini, \(jam)") }
        if kalender.isDate(self, inSameDayAs: kalender.hari(1, dari: kini)) {
            return String(localized: "Besok, \(jam)")
        }
        if kalender.isDate(self, inSameDayAs: kalender.hari(-1, dari: kini)) {
            return String(localized: "Kemarin, \(jam)")
        }
        return String(localized: "\(formatted(.hariTanggal)), \(jam)")
    }
}

/// "Kertas titipan" di Figma: isi titipan dan jam bukanya.
struct KertasTitipan: View {
    enum Warna { case mentega, lavender }

    let isi: String
    let waktu: String
    var warna = Warna.mentega

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(isi)
                .font(.body.weight(.semibold))
                .foregroundStyle(Color(.teksUtama))
                .lineLimit(3)
            HStack(spacing: 6) {
                Image(.ikonClock).resizable().frame(width: 18, height: 18).accessibilityHidden(true)
                Text(waktu).font(.footnote.weight(.semibold))
            }
            .foregroundStyle(warna == .mentega ? Color(.diAtasMentega) : Color(.diAtasLavender))
        }
        .multilineTextAlignment(.leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, minHeight: 86, alignment: .leading)
        .background(warna == .mentega ? Color(.mentega) : Color(.lavender), in: .rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}
