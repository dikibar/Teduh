import Foundation
import Observation
import TeduhCore

public enum KeadaanDetak<Isi: Sendable & Equatable>: Sendable, Equatable {
    case memuat
    case ada(Isi)
    /// Bisa berarti tidak ada sampel atau akses tidak tersedia. Apple tidak memberi tahu bedanya.
    case kosong
    case gagal
    /// Pengguna belum menyalakan data detak di Teduh.
    case mati
}

public struct DetakSepekan: Sendable, Equatable {
    public let hari: [RentangHari]
    /// `nil` bila riwayatnya belum cukup.
    public let pola: PolaPribadi?

    public init(hari: [RentangHari], pola: PolaPribadi?) {
        self.hari = hari
        self.pola = pola
    }
}

/// Membaca detak untuk ditinjau pengguna. Hasilnya tidak disimpan.
@Observable
@MainActor
public final class TinjauanDetak {
    private let ruang: RuangTeduh
    @ObservationIgnored private let pembaca: any PembacaDetak

    public init(ruang: RuangTeduh, pembaca: any PembacaDetak) {
        self.ruang = ruang
        self.pembaca = pembaca
    }

    public func sekitar(_ momen: Momen, pada kini: Date = .now) async -> KeadaanDetak<[SampelDetak]> {
        guard ruang.pengaturanAjakan.detak else { return .mati }
        guard let rentang = JendelaTinjauan.rentang(untuk: momen.waktu, sekarang: kini)
        else { return .kosong }
        do {
            let sampel = try await pembaca.sampel(dalam: rentang)
            return sampel.isEmpty ? .kosong : .ada(sampel)
        } catch {
            return .gagal
        }
    }

    public func sepekan(pada kini: Date = .now) async -> KeadaanDetak<DetakSepekan> {
        guard ruang.pengaturanAjakan.detak else { return .mati }
        do {
            let awal = Calendar.teduh.tujuhHari(sampai: kini)[0]
            let hari = RentangHari.dari(
                try await pembaca.sampel(dalam: DateInterval(start: awal, end: kini)))
            guard !hari.isEmpty else { return .kosong }
            return .ada(DetakSepekan(hari: hari, pola: try await pola(pada: kini)))
        } catch {
            return .gagal
        }
    }

    /// Hari ini tidak ikut, supaya perubahan yang sedang dibandingkan tidak menggeser pembandingnya.
    func pola(pada kini: Date) async throws -> PolaPribadi? {
        let akhir = Calendar.teduh.startOfDay(for: kini)
        let sampel = try await pembaca.sampel(
            dalam: DateInterval(start: Riwayat.batas(sekarang: akhir), end: akhir))
        return await Task.detached { PolaPribadi(sampel: sampel) }.value
    }
}
