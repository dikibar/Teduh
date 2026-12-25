import MediaPlayer
import Observation

/// Daftar putar milik pengguna di aplikasi Musik. Teduh hanya membaca nama dan jumlah lagunya, lalu memutarnya.
@Observable
@MainActor
final class MusikPengguna {
    struct Daftar: Identifiable, Hashable {
        let id: UInt64
        let nama: String
        let jumlah: Int
    }

    enum Keadaan: Equatable {
        case memuat, ditolak, kosong
        case ada([Daftar])
    }

    static let pilihanMenit = [15, 30]

    private(set) var keadaan = Keadaan.memuat
    private(set) var berputar = false
    private(set) var gagal = false
    @ObservationIgnored private var sejak: Date?
    @ObservationIgnored private var terkumpul: TimeInterval = 0
    @ObservationIgnored private var terakhir: (id: Daftar.ID, menit: Int?)?
    private var pemutar: MPMusicPlayerController { .applicationMusicPlayer }

    init() {}

    #if DEBUG
        init(contoh: [Daftar]) { keadaan = .ada(contoh) }
    #endif

    /// Lama musik benar-benar terdengar di sesi ini.
    var terpakai: TimeInterval { terkumpul + (sejak.map { Date.now.timeIntervalSince($0) } ?? 0) }

    /// Izin baru diminta saat pengguna memilih "Musikku".
    func muat() async {
        #if DEBUG
            if case .ada = keadaan { return }
        #endif
        guard await MPMediaLibrary.requestAuthorization() == .authorized else {
            keadaan = .ditolak
            return
        }
        let semua = daftarPutar.map { satu in
            Daftar(id: satu.persistentID, nama: satu.name ?? "", jumlah: satu.count)
        }
        keadaan = semua.isEmpty ? .kosong : .ada(semua)
    }

    /// Batas waktu dipasang sebagai akhir antrean, supaya tetap berhenti walau Teduh sedang ditidurkan sistem.
    func putar(_ daftar: Daftar, menit: Int?) {
        if let terakhir, terakhir == (daftar.id, menit) {
            pemutar.play()
        } else {
            guard let isi = daftarPutar.first(where: { $0.persistentID == daftar.id }) else {
                gagal = true
                return
            }
            pemutar.repeatMode = .none
            pemutar.shuffleMode = .off
            pemutar.setQueue(with: antrean(isi.items, sampai: menit.map { Double($0) * 60 }))
            pemutar.play()
            terakhir = (daftar.id, menit)
        }
        gagal = false
        berputar = true
        sejak = sejak ?? .now
    }

    func jeda() {
        guard berputar else { return }
        pemutar.pause()
        berhentiMenghitung()
    }

    func berhenti() {
        guard terakhir != nil else { return }
        pemutar.stop()
        terakhir = nil
        berhentiMenghitung()
        terkumpul = 0
    }

    /// Musik bisa berhenti sendiri di akhir antrean, atau dihentikan dari Pusat Kontrol.
    func pantau() async {
        guard keadaan != .ditolak else { return }
        let pemutar = pemutar
        pemutar.beginGeneratingPlaybackNotifications()
        defer { pemutar.endGeneratingPlaybackNotifications() }
        let kabar = NotificationCenter.default.notifications(
            named: .MPMusicPlayerControllerPlaybackStateDidChange
        ).map { _ in }
        for await _ in kabar where berputar {
            if [.stopped, .paused, .interrupted].contains(pemutar.playbackState) { berhentiMenghitung() }
        }
    }

    private var daftarPutar: [MPMediaPlaylist] {
        (MPMediaQuery.playlists().collections ?? []).compactMap { $0 as? MPMediaPlaylist }
            .filter { $0.count > 0 }
    }

    private func antrean(_ lagu: [MPMediaItem], sampai batas: TimeInterval?)
        -> MPMusicPlayerMediaItemQueueDescriptor
    {
        guard let batas else {
            return MPMusicPlayerMediaItemQueueDescriptor(itemCollection: MPMediaItemCollection(items: lagu))
        }
        var sisa = batas
        var isi: [MPMediaItem] = []
        for satu in lagu where sisa > 0 {
            isi.append(satu)
            sisa -= satu.playbackDuration
        }
        let hasil = MPMusicPlayerMediaItemQueueDescriptor(itemCollection: MPMediaItemCollection(items: isi))
        if sisa < 0, let ujung = isi.last { hasil.setEndTime(ujung.playbackDuration + sisa, for: ujung) }
        return hasil
    }

    private func berhentiMenghitung() {
        terkumpul = terpakai
        sejak = nil
        berputar = false
    }
}
