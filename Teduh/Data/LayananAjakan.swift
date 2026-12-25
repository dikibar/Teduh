import HealthKit
import Observation
import TeduhCore
import UserNotifications

/// Menghubungkan sampel baru, aturan di TeduhCore, dan notifikasi. Tidak berbuat apa pun sampai kedua sakelar menyala.
@Observable
@MainActor
final class LayananAjakan: NSObject {
    private static let kategori = "ajakan"
    private let ruang: RuangTeduh
    @ObservationIgnored private let pembaca = PembacaHealthKit()
    @ObservationIgnored private let pusat = UNUserNotificationCenter.current()
    @ObservationIgnored private var pengamat: HKObserverQuery?
    @ObservationIgnored private var sedangMemeriksa = false

    init(ruang: RuangTeduh) {
        self.ruang = ruang
    }

    /// Dipanggil saat aplikasi diluncurkan, juga bila sistem membangunkannya di latar.
    func mulai() {
        pusat.delegate = self
        pusat.setNotificationCategories([
            UNNotificationCategory(
                identifier: Self.kategori,
                actions: [
                    UNNotificationAction(
                        identifier: "buka", title: String(localized: "Buka"), options: .foreground)
                ], intentIdentifiers: [])
        ])
        perbaruiPengamat()
    }

    // MARK: Izin, hanya sesudah pengguna menyalakan sakelarnya

    /// - Returns: `false` bila notifikasi ditolak di Pengaturan iPhone.
    func ubahNotifikasi(_ menyala: Bool) async -> Bool {
        var diizinkan = false
        if menyala {
            diizinkan = (try? await pusat.requestAuthorization(options: [.alert, .sound])) ?? false
        }
        ruang.pengaturanAjakan.notifikasi = diizinkan
        // Menyalakan notifikasi berarti bersedia diajak; jawabannya ikut disesuaikan.
        if diizinkan, ruang.jawaban.ajakan == .jangan { ruang.jawaban.ajakan = .boleh }
        perbaruiPengamat()
        return diizinkan == menyala
    }

    func ubahDetak(_ menyala: Bool) async -> Bool {
        var berhasil = !menyala
        if menyala, PembacaHealthKit.tersedia {
            berhasil = (try? await pembaca.mintaIzin()) != nil
        }
        ruang.pengaturanAjakan.detak = menyala && berhasil
        perbaruiPengamat()
        return berhasil
    }

    /// Izin bisa dicabut dari Pengaturan iPhone kapan saja.
    func cocokkanIzin() async {
        guard ruang.pengaturanAjakan.notifikasi else { return }
        let ditolak = await pusat.notificationSettings().authorizationStatus == .denied
        // "Jangan dulu" juga berarti detak tidak perlu dibaca lagi.
        if ditolak || ruang.jawaban.ajakan == .jangan {
            ruang.pengaturanAjakan.notifikasi = false
            perbaruiPengamat()
        }
    }

    // MARK: Sampel baru

    private func perbaruiPengamat() {
        guard PembacaHealthKit.tersedia else { return }
        let perlu = ruang.pengaturanAjakan.notifikasi && ruang.pengaturanAjakan.detak
        if perlu, pengamat == nil {
            let baru = HKObserverQuery(sampleType: PembacaHealthKit.jenis, predicate: nil) {
                [weak self] _, selesai, galat in
                nonisolated(unsafe) let selesai = selesai
                Task { @MainActor in
                    if galat == nil { await self?.periksa() }
                    // Tanpa konfirmasi ini, sistem berhenti membangunkan aplikasi.
                    selesai()
                }
            }
            PembacaHealthKit.gudang.execute(baru)
            PembacaHealthKit.gudang.enableBackgroundDelivery(
                for: PembacaHealthKit.jenis, frequency: .immediate
            ) { _, _ in }
            pengamat = baru
        } else if !perlu, let lama = pengamat {
            PembacaHealthKit.gudang.stop(lama)
            PembacaHealthKit.gudang.disableBackgroundDelivery(for: PembacaHealthKit.jenis) { _, _ in }
            pengamat = nil
        }
    }

    func periksa() async {
        guard !sedangMemeriksa else { return }
        sedangMemeriksa = true
        defer { sedangMemeriksa = false }
        await cocokkanIzin()
        guard let sampel = try? await pembaca.terbaru() else { return }

        var penimbang = ruang.penimbang
        // Riwayat 30 hari hanya dibaca bila syarat lain sudah terpenuhi.
        if case .lewati(let alasan) = penimbang.timbang(sampel, pada: .now), alasan != .polaBelumCukup {
            return ruang.catatLewat(alasan)
        }
        let pola = try? await pola()
        // Disusun ulang, karena jeda atau sakelar bisa berubah selama riwayat dibaca.
        penimbang = ruang.penimbang
        penimbang.pola = pola
        switch penimbang.timbang(sampel, pada: .now) {
        case .lewati(let alasan): ruang.catatLewat(alasan)
        case .ajak(let bpm, let waktuUkur, let pola):
            guard let aktivitas = ruang.saran.first else { return }
            await kirim(Ajakan(waktu: .now, waktuUkur: waktuUkur, bpm: bpm, pola: pola, aktivitas: aktivitas))
        }
    }

    /// Hari ini tidak ikut, supaya perubahan yang sedang dibandingkan tidak menggeser pembandingnya.
    func pola() async throws -> PolaPribadi? {
        let akhir = Calendar.teduh.startOfDay(for: .now)
        let sampel = try await pembaca.sampel(
            dalam: DateInterval(start: akhir.addingTimeInterval(-30 * 86400), end: akhir))
        return await Task.detached { PolaPribadi(sampel: sampel) }.value
    }

    /// Pratinjau selalu netral: tanpa angka dan tanpa alasan, karena layar terkunci bisa dilihat orang lain.
    private func kirim(_ ajakan: Ajakan) async {
        let isi = UNMutableNotificationContent()
        isi.title = String(localized: "Mau jeda sebentar?")
        isi.categoryIdentifier = Self.kategori
        isi.userInfo = ["ajakan": ajakan.id.uuidString]
        do {
            try await pusat.add(
                UNNotificationRequest(identifier: ajakan.id.uuidString, content: isi, trigger: nil))
            ruang.catat(ajakan)
        } catch {}
    }
}

#if DEBUG
    extension LayananAjakan {
        /// Untuk uji: melewati HealthKit, tetapi memakai notifikasi yang sama. Hanya dengan penyimpanan kosong.
        func kirimContoh() async {
            guard UserDefaults.standard.bool(forKey: "dataBaru"), await ubahNotifikasi(true) else { return }
            ruang.pengaturanAjakan.detak = true
            await kirim(
                Ajakan(
                    waktu: .now, waktuUkur: .now, bpm: 92, pola: PolaPribadi(bawah: 68, atas: 80),
                    aktivitas: .amatiSekitar))
        }
    }
#endif

extension LayananAjakan: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
        withCompletionHandler selesai: @escaping () -> Void
    ) {
        let id = (response.notification.request.content.userInfo["ajakan"] as? String).flatMap(UUID.init)
        let dibuka = response.actionIdentifier != UNNotificationDismissActionIdentifier
        nonisolated(unsafe) let selesai = selesai
        // UIKit meminta konfirmasinya di thread utama.
        Task { @MainActor in
            if let id, dibuka { ruang.bukaAjakan(id) }
            selesai()
        }
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions { [.banner, .list] }
}
