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

extension Date {
    /// "lima" untuk 17.00. Jam yang tidak bulat ditulis dengan angka.
    fileprivate var jamLisan: String {
        let bagian = Calendar.teduh.dateComponents([.hour, .minute], from: self)
        guard bagian.minute == 0, let jam = bagian.hour else { return self.jam(di: .current) }
        let gaya = NumberFormatter()
        gaya.numberStyle = .spellOut
        gaya.locale = Locale(identifier: "id_ID")
        return gaya.string(from: NSNumber(value: (jam + 11) % 12 + 1)) ?? self.jam(di: .current)
    }
}

extension Titipan {
    var kapanDibuka: LocalizedStringResource {
        let kalender = Calendar.teduh
        let jam = buka.jam(di: .current)
        if kalender.isDate(buka, inSameDayAs: .now) { return "Kita buka jam \(jam), selama \(menit) menit." }
        if kalender.isDate(buka, inSameDayAs: kalender.hari(1, dari: .now)) {
            return "Kita buka besok jam \(jam), selama \(menit) menit."
        }
        return "Kita buka \(buka.formatted(.hariTanggal)) jam \(jam), selama \(menit) menit."
    }
}

extension Titipan.SaatMuncul {
    func nama(buka: Date) -> String {
        switch self {
        case .bilangNanti: String(localized: "Bilang “nanti jam \(buka.jamLisan)”")
        case .halKecil: String(localized: "Kerjakan satu hal kecil")
        case .sebutLima: Bekal.Tindakan.sebutLima.nama
        case .sendiri(let isi): Bekal.Tindakan.sendiri(isi).nama
        }
    }

    /// Sambungan setelah kata "aku".
    func sambungan(buka: Date) -> String {
        let nama = nama(buka: buka)
        return nama.prefix(1).lowercased() + nama.dropFirst() + "."
    }
}

extension WaktuBuka {
    func nama(pada tanggal: Date) -> LocalizedStringResource {
        switch self {
        case .nantiSore: "Nanti sore"
        // Lewat tengah malam, paginya masih di hari yang sama.
        case .besokPagi: Calendar.teduh.isDateInToday(tanggal) ? "Nanti pagi" : "Besok pagi"
        }
    }
}

extension LangkahKecil.Kapan {
    var nama: LocalizedStringResource {
        switch self {
        case .sekarang: "Sekarang"
        case .malamIni: "Malam ini"
        case .besokPagi: "Besok pagi"
        }
    }

    var dalamKalimat: String {
        String(localized: nama).lowercased()
    }
}

extension SesiStoples.Hasil {
    var nama: LocalizedStringResource {
        switch self {
        case .sudahNggak: "Sudah nggak kepikiran"
        case .dibiarkan: "Dibiarkan dulu"
        case .dititipLagi: "Dititip lagi ke besok"
        case .langkah(let langkah): "Satu langkah kecil, \(langkah.kapan.dalamKalimat)"
        }
    }
}
