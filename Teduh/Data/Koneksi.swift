import Network
import Observation

/// Hanya memberi tahu ada tidaknya jaringan. Tidak mengirim apa pun.
@Observable
@MainActor
final class Koneksi {
    private(set) var tersambung = true
    @ObservationIgnored private let pantau: NWPathMonitor?

    init() {
        let pantau = NWPathMonitor()
        self.pantau = pantau
        pantau.pathUpdateHandler = { [weak self] jalur in
            let tersambung = jalur.status == .satisfied
            Task { @MainActor in self?.tersambung = tersambung }
        }
        pantau.start(queue: .global(qos: .utility))
    }

    /// Keadaan tetap untuk galeri.
    init(tersambung: Bool) {
        self.tersambung = tersambung
        pantau = nil
    }
}
