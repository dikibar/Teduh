import Foundation
import TeduhAplikasi

/// Merakit aplikasi Watch. Satu untuk seluruh umurnya, supaya ajakan yang dibuka saat peluncuran tidak hilang.
@MainActor
enum IntiJam {
    static let ruang = RuangJam(laci: Laci(folder: folder), penghubung: PenghubungWatch())

    private static var folder: URL {
        #if DEBUG
            if UserDefaults.standard.bool(forKey: "dataBaru") {
                return .temporaryDirectory.appending(path: UUID().uuidString)
            }
        #endif
        return .applicationSupportDirectory.appending(path: "Teduh")
    }
}
