import Foundation
import Testing

/// Menjaga konfigurasi yang diwajibkan requirement agar tidak hilang tanpa sengaja.
struct KonfigurasiTests {
    private let info = Bundle.main.infoDictionary ?? [:]

    @Test func alasanMembacaDataKesehatanTersedia() throws {
        let alasan = try #require(info["NSHealthShareUsageDescription"] as? String)
        #expect(!alasan.isEmpty)
    }

    /// Teduh hanya membaca Apple Health, tidak pernah menulis.
    @Test func tidakMemintaIzinMenulis() {
        #expect(info["NSHealthUpdateUsageDescription"] == nil)
    }

    /// "Lanjut tanpa data" harus tetap berfungsi, jadi HealthKit tidak boleh diwajibkan.
    @Test func healthKitTidakDiwajibkan() {
        let wajib = info["UIRequiredDeviceCapabilities"] as? [String] ?? []
        #expect(!wajib.contains("healthkit"))
    }
}
