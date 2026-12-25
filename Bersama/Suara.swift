import AVFoundation
import Observation
import SwiftUI
import TeduhCore

/// Semua suara tersimpan di perangkat, jadi tidak ada yang perlu diunduh.
enum Suara: String, CaseIterable, Identifiable {
    case hujan, ombak, daun, api

    var id: Self { self }

    /// Watch hanya memuat dua suara.
    var berkas: URL? { Bundle.main.url(forResource: rawValue, withExtension: "caf") }
    var diWatch: Bool { self == .hujan || self == .daun }
    static let tersedia = allCases.filter { $0.berkas != nil }

    var nama: LocalizedStringResource {
        switch self {
        case .hujan: "Hujan di atap"
        case .ombak: "Ombak pelan"
        case .daun: "Daun tertiup angin"
        case .api: "Api unggun"
        }
    }

    var namaPendek: LocalizedStringResource {
        switch self {
        case .hujan: "Hujan"
        case .ombak: "Ombak"
        case .daun: "Daun"
        case .api: "Api"
        }
    }

    var berikutnya: Suara {
        let semua = Self.tersedia
        guard let letak = semua.firstIndex(of: self) else { return self }
        return semua[(letak + 1) % semua.count]
    }
}

/// Memutar satu suara berulang sampai waktunya habis atau dihentikan.
@Observable
@MainActor
final class PemutarSuara {
    static let durasiAwal: TimeInterval = 15 * 60

    private(set) var suara: Suara
    private(set) var jam: PenghitungSesi
    private(set) var gagal = false
    private(set) var bersuara = false
    let mulai = Date.now
    @ObservationIgnored private var pemutar: AVAudioPlayer?

    init(suara: Suara = Suara.tersedia.first ?? .hujan, durasi: TimeInterval = PemutarSuara.durasiAwal) {
        self.suara = suara
        jam = PenghitungSesi(durasi: durasi, mulai: .now)
    }

    var terpakai: TimeInterval { jam.terpakai(pada: .now) }

    func putar() {
        jam.lanjut(pada: .now)
        do {
            let sesi = AVAudioSession.sharedInstance()
            try sesi.setCategory(.playback)
            try sesi.setActive(true)
            if pemutar == nil {
                guard let berkas = suara.berkas else { throw CocoaError(.fileNoSuchFile) }
                pemutar = try AVAudioPlayer(contentsOf: berkas)
                pemutar?.numberOfLoops = -1
                pemutar?.volume = 0
            }
            guard pemutar?.play() == true else { throw CocoaError(.fileReadUnknown) }
            // Masuk perlahan supaya tidak mengagetkan.
            pemutar?.setVolume(1, fadeDuration: 1.5)
            gagal = false
            bersuara = true
        } catch {
            gagal = true
            jeda()
        }
    }

    func jeda() {
        jam.jeda(pada: .now)
        pemutar?.pause()
        bersuara = false
    }

    func ganti(ke baru: Suara) {
        guard baru != suara else { return }
        pemutar?.stop()
        pemutar = nil
        suara = baru
        putar()
    }

    /// Menghitung ulang dari sekarang; lama yang sudah didengar tetap dicatat terpisah.
    func atur(sisa: TimeInterval) { jam.ubah(sisa: sisa, pada: .now) }

    func berhenti() {
        jeda()
        pemutar = nil
        // Bila gagal, hanya audio aplikasi lain yang tidak langsung lanjut.
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    /// Selesai saat waktu habis. Dibatalkan bersama tampilannya.
    func tungguHabis() async -> Bool {
        while !jam.dijeda {
            let sisa = jam.sisa(pada: .now)
            if sisa <= 0 { return true }
            do { try await Task.sleep(for: .seconds(sisa), tolerance: .milliseconds(100)) } catch {
                return false
            }
        }
        return false
    }

    /// Telepon atau aplikasi lain mengambil alih suara, atau headphone dicabut.
    func pantauGangguan() async {
        async let sela: Void = {
            for await kabar in NotificationCenter.default.notifications(
                named: AVAudioSession.interruptionNotification
            )
            .map({ $0.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt })
            where kabar == AVAudioSession.InterruptionType.began.rawValue { await self.jeda() }
        }()
        async let cabut: Void = {
            for await kabar in NotificationCenter.default.notifications(
                named: AVAudioSession.routeChangeNotification
            )
            .map({ $0.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt })
            where kabar == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue {
                await self.jeda()
            }
        }()
        _ = await (sela, cabut)
    }
}
