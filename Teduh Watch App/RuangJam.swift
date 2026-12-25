import Foundation
import Observation
import TeduhCore

/// Data di Apple Watch. Semua tindakan bekerja dari sini, tanpa menunggu iPhone.
@Observable
@MainActor
final class RuangJam {
    private(set) var momen: [Momen] = []
    private(set) var kiriman = KirimanKeJam()
    @ObservationIgnored private var belumTerkirim: Set<Momen.ID> = []
    @ObservationIgnored private var bisaDiurungkan: Momen.ID?
    /// Kabar tentang ajakan yang belum sampai ke iPhone, menurut tandanya.
    @ObservationIgnored private var kabar: [String: KirimanKePonsel] = [:]
    /// Dibuka dari notifikasi sebelum penjelasannya tiba dari iPhone.
    @ObservationIgnored private var menungguAjakan: (id: Ajakan.ID, sejak: Date)?
    /// Ajakan yang baru dibuka dari notifikasi.
    var ajakanTerbuka: Ajakan?
    /// Hanya mengubah keterangan di layar. Semua latihan tetap jalan tanpa iPhone.
    private(set) var ponselTerjangkau = true
    let laci: Laci?
    @ObservationIgnored private let penghubung: Penghubung?
    private let asal: AsalMomen

    var saran: Aktivitas? { kiriman.saran.first(where: Aktivitas.pilihanJam.contains) }

    init() {
        asal = .manual
        let penghubung = Penghubung()
        self.penghubung = penghubung
        let laci = Laci(folder: Self.folder)
        self.laci = laci
        momen = Riwayat.pangkas(laci.baca([Momen].self, dari: "momen") ?? [], sekarang: .now)
        kiriman = laci.baca(KirimanKeJam.self, dari: "kiriman") ?? KirimanKeJam()
        belumTerkirim = laci.baca(Set<Momen.ID>.self, dari: "antrean") ?? []
        kabar = laci.baca([String: KirimanKePonsel].self, dari: "kabar") ?? [:]
        penghubung.saatTerjangkau = { [weak self] in self?.ponselTerjangkau = $0 }
        penghubung.saatKonteks = { [weak self] in self?.terima($0) }
        penghubung.saatAktif = { [weak self] in self?.kirimAntrean() }
        penghubung.saatTerkirim = { [weak self] in self?.tandaiTerkirim($0) }
        penghubung.mulai()
    }

    var orang: [OrangTepercaya] { kiriman.orang ?? [] }
    var pesan: [PesanDiri] { kiriman.pesan ?? [] }

    /// Hanya di memori, untuk pratinjau dan uji.

    init(contoh kiriman: KirimanKeJam, ponselTerjangkau: Bool = true) {
        self.ponselTerjangkau = ponselTerjangkau
        asal = .simulasi
        self.kiriman = kiriman
        laci = nil
        penghubung = nil
    }

    private static var folder: URL {
        #if DEBUG
            if UserDefaults.standard.bool(forKey: "dataBaru") {
                return .temporaryDirectory.appending(path: UUID().uuidString)
            }
        #endif
        return URL.applicationSupportDirectory.appending(path: "Teduh")
    }

    // MARK: Momen

    /// Belum dikirim ke iPhone sampai layar konfirmasi ditutup, supaya masih bisa diurungkan.
    func tandai(pada waktu: Date) -> Momen.ID {
        let satu = Momen(waktu: waktu, asal: asal)
        bisaDiurungkan = satu.id
        return catat(satu)
    }

    func urungkan(_ id: Momen.ID) {
        momen.removeAll { $0.id == id }
        belumTerkirim.remove(id)
        simpan()
    }

    func selesaiMenandai() {
        bisaDiurungkan = nil
        kirimAntrean()
    }

    func catat(_ aktivitas: Aktivitas, mulai: Date, durasi: TimeInterval, status: StatusSesi) -> Momen.ID {
        catat(
            Momen(waktu: mulai, asal: asal, sesi: Sesi(aktivitas: aktivitas, status: status, durasi: durasi)))
    }

    private func catat(_ satu: Momen) -> Momen.ID {
        momen = Riwayat.pangkas(Riwayat.gabung(momen, dengan: [satu]), sekarang: .now)
        belumTerkirim.insert(satu.id)
        simpan()
        kirimAntrean()
        return satu.id
    }

    func tanggapi(_ id: Momen.ID, _ respons: Respons) {
        guard var satu = momen.first(where: { $0.id == id }), satu.sesi != nil else { return }
        satu.sesi?.respons = respons
        satu.revisi += 1
        _ = catat(satu)
    }

    // MARK: Ajakan

    func bukaAjakan(_ id: Ajakan.ID) {
        kabari(.ajakan(id: id, ketepatan: nil), tanda: "\(id.uuidString)#buka")
        if let ajakan = kiriman.ajakan, ajakan.id == id {
            ajakanTerbuka = ajakan
        } else {
            menungguAjakan = (id, .now)
        }
    }

    /// Latihan yang sudah dimulai tidak disela oleh penjelasan yang tiba belakangan.
    func latihanDimulai() { menungguAjakan = nil }

    func nilaiWaktu(_ id: Ajakan.ID, _ ketepatan: KetepatanWaktu) {
        kabari(.ajakan(id: id, ketepatan: ketepatan), tanda: "\(id.uuidString)#waktu")
    }

    func jedaAjakan(_ lama: LamaJeda) {
        let kini = Date.now
        kabari(.jeda(lama, sejak: kini), tanda: "jeda#\(kini.timeIntervalSince1970)")
    }

    private func kabari(_ satu: KirimanKePonsel, tanda: String) {
        kabar[tanda] = satu
        laci?.simpan(kabar, ke: "kabar")
        kirimAntrean()
    }

    // MARK: Sinkronisasi

    private func terima(_ data: Data) {
        guard let baru = (try? KirimanKeJam(data: data))?.melengkapi(kiriman) else { return }
        kiriman = baru
        laci?.simpan(baru, ke: "kiriman")
        if let menunggu = menungguAjakan, let ajakan = baru.ajakan, ajakan.id == menunggu.id {
            menungguAjakan = nil
            if menunggu.sejak.timeIntervalSinceNow > -180 { ajakanTerbuka = ajakan }
        }
        guard let batas = baru.hapusSebelum, momen.contains(where: { $0.waktu <= batas }) else { return }
        momen.removeAll { $0.waktu <= batas }
        belumTerkirim.formIntersection(momen.map(\.id))
        simpan()
    }

    /// Tiap revisi punya tanda sendiri, supaya tanggapan yang menyusul tidak dianggap sudah terkirim.
    private func kirimAntrean() {
        for (tanda, satu) in kabar {
            if let data = try? satu.data() { penghubung?.kirimCatatan(data, id: tanda) }
        }
        for satu in momen where belumTerkirim.contains(satu.id) && satu.id != bisaDiurungkan {
            guard let data = try? KirimanKePonsel.momen(satu).data() else { continue }
            penghubung?.kirimCatatan(data, id: Self.tanda(satu))
        }
    }

    private func tandaiTerkirim(_ tanda: String) {
        if kabar.removeValue(forKey: tanda) != nil {
            laci?.simpan(kabar, ke: "kabar")
            return
        }
        guard let satu = momen.first(where: { Self.tanda($0) == tanda }) else { return }
        belumTerkirim.remove(satu.id)
        simpan()
    }

    private static func tanda(_ satu: Momen) -> String { "\(satu.id.uuidString)#\(satu.revisi)" }

    private func simpan() {
        laci?.simpan(momen, ke: "momen")
        laci?.simpan(belumTerkirim, ke: "antrean")
    }
}

extension Aktivitas {
    static let pilihanJam = diWatch
}
