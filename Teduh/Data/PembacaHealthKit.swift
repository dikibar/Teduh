import HealthKit
import TeduhCore

/// Hanya membaca detak jantung. Teduh tidak pernah menulis ke Apple Health.
struct PembacaHealthKit: PembacaDetak {
    static let gudang = HKHealthStore()
    static let jenis = HKQuantityType(.heartRate)
    static var tersedia: Bool { HKHealthStore.isHealthDataAvailable() }

    /// Apple tidak memberi tahu apakah pengguna menolak; hasilnya sama dengan tidak ada data.
    func mintaIzin() async throws {
        try await Self.gudang.requestAuthorization(toShare: [], read: [Self.jenis])
    }

    func sampel(dalam rentang: DateInterval) async throws -> [SampelDetak] {
        let batas = HKQuery.predicateForSamples(withStart: rentang.start, end: rentang.end)
        return try await ambil(batas, urut: .forward, paling: nil)
    }

    func terbaru() async throws -> SampelDetak? {
        try await ambil(nil, urut: .reverse, paling: 1).first
    }

    private func ambil(_ batas: NSPredicate?, urut: SortOrder, paling: Int?) async throws -> [SampelDetak] {
        guard Self.tersedia else { return [] }
        let hasil = try await HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: Self.jenis, predicate: batas)],
            sortDescriptors: [SortDescriptor(\.startDate, order: urut)], limit: paling
        ).result(for: Self.gudang)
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
