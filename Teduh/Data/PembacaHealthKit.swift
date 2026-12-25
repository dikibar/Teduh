import HealthKit
import TeduhAplikasi
import TeduhCore

/// Hanya membaca detak jantung. Teduh tidak pernah menulis ke Apple Health.
final class PembacaHealthKit: PembacaDetak {
    private let gudang = HKHealthStore()
    private let jenis = HKQuantityType(.heartRate)
    private var pengamat: HKObserverQuery?

    var tersedia: Bool { HKHealthStore.isHealthDataAvailable() }

    /// Apple tidak memberi tahu apakah pengguna menolak; hasilnya sama dengan tidak ada data.
    func mintaIzin() async throws {
        try await gudang.requestAuthorization(toShare: [], read: [jenis])
    }

    func sampel(dalam rentang: DateInterval) async throws -> [SampelDetak] {
        let batas = HKQuery.predicateForSamples(withStart: rentang.start, end: rentang.end)
        return try await ambil(batas, urut: .forward, paling: nil)
    }

    func terbaru() async throws -> SampelDetak? {
        try await ambil(nil, urut: .reverse, paling: 1).first
    }

    func pantau(_ saatAdaSampel: @escaping @MainActor () async -> Void) {
        guard pengamat == nil else { return }
        let baru = HKObserverQuery(sampleType: jenis, predicate: nil) { _, selesai, galat in
            nonisolated(unsafe) let selesai = selesai
            Task { @MainActor in
                if galat == nil { await saatAdaSampel() }
                // Tanpa konfirmasi ini, sistem berhenti membangunkan aplikasi.
                selesai()
            }
        }
        gudang.execute(baru)
        // Bila gagal, sampel baru tetap diperiksa selama aplikasi terbuka.
        gudang.enableBackgroundDelivery(for: jenis, frequency: .immediate) { _, _ in }
        pengamat = baru
    }

    func berhentiMemantau() {
        guard let pengamat else { return }
        gudang.stop(pengamat)
        // Bila gagal, sistem membangunkan aplikasi tanpa pengamat dan tidak ada yang terjadi.
        gudang.disableBackgroundDelivery(for: jenis) { _, _ in }
        self.pengamat = nil
    }

    /// Hanya yang direkam Apple Watch (R4). Disaring di HealthKit supaya batas jumlah berlaku sesudahnya.
    private func ambil(_ waktu: NSPredicate?, urut: SortOrder, paling: Int?) async throws -> [SampelDetak] {
        guard tersedia else { return [] }
        let dariWatch = HKQuery.predicateForObjects(
            withDeviceProperty: HKDevicePropertyKeyModel, allowedValues: ["Watch"])
        let batas = NSCompoundPredicate(andPredicateWithSubpredicates: [dariWatch, waktu].compactMap { $0 })
        let hasil = try await HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: jenis, predicate: batas)],
            sortDescriptors: [SortDescriptor(\.startDate, order: urut)], limit: paling
        ).result(for: gudang)
        let satuan = HKUnit.count().unitDivided(by: .minute())
        return hasil.map {
            SampelDetak(waktu: $0.startDate, bpm: $0.quantity.doubleValue(for: satuan), gerak: Self.gerak($0))
        }
    }

    private static func gerak(_ satu: HKQuantitySample) -> KonteksGerak {
        let nilai = satu.metadata?[HKMetadataKeyHeartRateMotionContext] as? NSNumber
        return switch nilai.flatMap({ HKHeartRateMotionContext(rawValue: $0.intValue) }) {
        case .sedentary: .diam
        case .active: .bergerak
        default: .tidakDiketahui
        }
    }
}
