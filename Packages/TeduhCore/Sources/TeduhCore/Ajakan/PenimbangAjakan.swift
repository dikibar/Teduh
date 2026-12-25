import Foundation

/// Memutuskan satu hal: apakah sampel baru ini cukup menjadi alasan untuk mengajak. Bila ragu, tidak mengajak.
/// Seluruh ambang adalah asumsi uji awal dan menunggu tinjauan klinisi.
public struct PenimbangAjakan: Sendable {
    public enum Keputusan: Hashable, Sendable {
        case ajak(bpm: Int, waktuUkur: Date, pola: PolaPribadi)
        case lewati(AlasanLewat)
    }

    /// Selisih minimal di atas pola, supaya naik turun biasa tidak menjadi alasan.
    public static let selisihMinimal = 8
    /// Paling banyak empat hari dengan ajakan dalam tujuh hari, supaya selalu ada hari tanpa ajakan.
    public static let hariPerMinggu = 4

    public var pengaturan: PengaturanAjakan
    public var kesediaan: KesediaanAjakan
    public var waktuTenang: WaktuTenang?
    public var pola: PolaPribadi?
    public var ajakan: [Ajakan]
    public var latihanTerakhir: Date?
    public var kalender: Calendar

    public init(
        pengaturan: PengaturanAjakan, kesediaan: KesediaanAjakan?, waktuTenang: WaktuTenang?,
        pola: PolaPribadi?, ajakan: [Ajakan], latihanTerakhir: Date?, kalender: Calendar = .teduh
    ) {
        self.pengaturan = pengaturan
        self.kesediaan = kesediaan ?? .jangan
        self.waktuTenang = waktuTenang
        self.pola = pola
        self.ajakan = ajakan
        self.latihanTerakhir = latihanTerakhir
        self.kalender = kalender
    }

    public func timbang(_ sampel: SampelDetak, pada kini: Date) -> Keputusan {
        guard pengaturan.notifikasi, pengaturan.detak, kesediaan != .jangan else { return .lewati(.mati) }
        if pengaturan.dijeda(pada: kini) { return .lewati(.dijeda) }
        if waktuTenang?.berlaku(padaJam: kalender.component(.hour, from: kini)) == true {
            return .lewati(.waktuTenang)
        }
        if let alasan = alasanFrekuensi(kini) { return .lewati(alasan) }
        // Detak biasanya masih berubah sesudah latihan.
        if let latihanTerakhir, kini.timeIntervalSince(latihanTerakhir) < 3600 {
            return .lewati(.baruBerlatih)
        }

        let umur = kini.timeIntervalSince(sampel.waktu)
        guard umur >= -60, umur <= Ajakan.umurSegar else { return .lewati(.datanyaTerlambat) }
        switch sampel.gerak {
        case .diam: break
        case .bergerak: return .lewati(.sedangBergerak)
        case .tidakDiketahui: return .lewati(.gerakTidakJelas)
        }
        guard let pola else { return .lewati(.polaBelumCukup) }
        let bpm = Int(sampel.bpm.rounded())
        guard bpm >= pola.atas + Self.selisihMinimal else { return .lewati(.sepertiBiasa) }
        return .ajak(bpm: bpm, waktuUkur: sampel.waktu, pola: pola)
    }

    private func alasanFrekuensi(_ kini: Date) -> AlasanLewat? {
        let hariIni = kalender.startOfDay(for: kini)
        let selisih = ajakan.compactMap {
            kalender.dateComponents([.day], from: kalender.startOfDay(for: $0.waktu), to: hariIni).day
        }
        if selisih.contains(where: { $0 <= 0 }) { return .sudahAda }

        let terakhir = ajakan.max { $0.waktu < $1.waktu }
        // "Kurang pas" menambah jarak, dan jam yang sama dihindari sampai ada tanggapan "pas" di jam itu.
        var jarak = kesediaan == .jarang ? 3 : 1
        if terakhir?.ketepatan == .kurangPas { jarak += 1 }
        if let dekat = selisih.min(), dekat < jarak { return .hariTanpaAjakan }
        if selisih.count(where: { $0 < 7 }) >= Self.hariPerMinggu { return .hariTanpaAjakan }

        let jam = kalender.component(.hour, from: kini)
        let jamSama =
            ajakan
            .filter { $0.ketepatan != nil && abs(kalender.component(.hour, from: $0.waktu) - jam) <= 1 }
            .max { $0.waktu < $1.waktu }
        return jamSama?.ketepatan == .kurangPas ? .jamKurangPas : nil
    }
}
