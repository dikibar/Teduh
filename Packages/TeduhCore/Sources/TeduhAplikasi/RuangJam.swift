import Foundation
import Observation
import TeduhCore

/// Data di Apple Watch. Semua tindakan bekerja dari sini, tanpa menunggu iPhone.
@Observable
@MainActor
public final class RuangJam {
    /// Ajakan yang dibuka dari notifikasi. Penjelasannya bisa tiba belakangan dari iPhone.
    public enum AjakanDibuka: Identifiable, Hashable, Sendable {
        case menunggu(Ajakan.ID)
        case ada(Ajakan)

        public var id: Ajakan.ID {
            switch self {
            case .menunggu(let id): id
            case .ada(let ajakan): ajakan.id
            }
        }
    }

    /// Satu kabar yang belum diakui iPhone.
    private struct Kabar: Codable {
        let isi: KirimanKePonsel
        let dibuat: Date
    }

    private enum Berkas: String { case momen, antrean, kabarTertunda, kiriman }

    public private(set) var momen: [Momen] = []
    public private(set) var ajakanDibuka: AjakanDibuka?
    /// Hanya mengubah keterangan di layar. Semua latihan tetap jalan tanpa iPhone.
    public private(set) var ponselTerjangkau = true
    private var kiriman = KirimanKeJam()
    @ObservationIgnored private var belumDiakui: Set<Momen.ID> = []
    @ObservationIgnored private var kabar: [String: Kabar] = [:]
    @ObservationIgnored private var bisaDiurungkan: Momen.ID?

    private let asal: AsalMomen
    private let laci: Laci?
    @ObservationIgnored private let penghubung: (any PenghubungPerangkat)?

    public init(laci: Laci, penghubung: (any PenghubungPerangkat)?) {
        asal = .manual
        self.laci = laci
        self.penghubung = penghubung
        muat()
        penghubung?.saatTerjangkau = { [weak self] in self?.jangkauanBerubah($0) }
        penghubung?.saatKonteks = { [weak self] in self?.terima($0) }
        penghubung?.saatAktif = { [weak self] in self?.kirimAntrean() }
        penghubung?.saatDiakui = { [weak self] in self?.keluarkan($0) }
        penghubung?.mulai()
    }

    /// Hanya di memori, untuk pratinjau dan uji.
    public init(contoh kiriman: KirimanKeJam, ponselTerjangkau: Bool = true) {
        asal = .simulasi
        laci = nil
        penghubung = nil
        self.kiriman = kiriman
        self.ponselTerjangkau = ponselTerjangkau
    }

    public var saran: Aktivitas? { kiriman.saran.first(where: Aktivitas.diWatch.contains) }
    public var orang: [OrangTepercaya] { kiriman.orang ?? [] }
    public var pesan: [PesanDiri] { kiriman.pesan ?? [] }
    public var gagalMenyimpan: Bool { laci?.gagalMenyimpan ?? false }

    /// Dipanggil saat aplikasi dibuka lagi.
    public func segarkan() {
        if laci?.cobaLagi() == true { muat() }
        kirimAntrean()
    }

    // MARK: Momen

    /// Belum dikirim ke iPhone sampai layar konfirmasi ditutup, supaya masih bisa diurungkan.
    public func tandai(pada waktu: Date) -> Momen.ID {
        let satu = Momen(waktu: waktu, asal: asal)
        bisaDiurungkan = satu.id
        return catat(satu)
    }

    public func urungkan(_ id: Momen.ID) {
        momen.removeAll { $0.id == id }
        belumDiakui.remove(id)
        simpanMomen()
    }

    public func selesaiMenandai() {
        bisaDiurungkan = nil
        kirimAntrean()
    }

    public func catat(
        _ aktivitas: Aktivitas, mulai: Date, durasi: TimeInterval, status: StatusSesi
    ) -> Momen.ID {
        catat(
            Momen(waktu: mulai, asal: asal, sesi: Sesi(aktivitas: aktivitas, status: status, durasi: durasi)))
    }

    public func tanggapi(_ id: Momen.ID, _ respons: Respons) {
        guard var satu = momen.first(where: { $0.id == id }), satu.sesi != nil else { return }
        satu.sesi?.respons = respons
        satu.revisi += 1
        _ = catat(satu)
    }

    private func catat(_ satu: Momen) -> Momen.ID {
        momen = berlaku(Riwayat.gabung(momen, dengan: [satu]))
        belumDiakui.insert(satu.id)
        simpanMomen()
        kirimAntrean()
        return satu.id
    }

    // MARK: Ajakan

    public func bukaAjakan(_ id: Ajakan.ID, pada kini: Date = .now) {
        kabari(.ajakan(id: id, ketepatan: nil, pada: kini), tanda: "\(id.uuidString)#buka")
        ajakanDibuka = kiriman.ajakan.flatMap { $0.id == id ? .ada($0) : nil } ?? .menunggu(id)
    }

    public func tutupAjakan() { ajakanDibuka = nil }

    public func nilaiWaktu(_ id: Ajakan.ID, _ ketepatan: KetepatanWaktu, pada kini: Date = .now) {
        kabari(
            .ajakan(id: id, ketepatan: ketepatan, pada: kini),
            tanda: "\(id.uuidString)#\(kini.timeIntervalSince1970)")
    }

    public func jedaAjakan(_ lama: LamaJeda, pada kini: Date = .now) {
        kabari(.jeda(lama, sejak: kini), tanda: "jeda#\(kini.timeIntervalSince1970)")
    }

    private func kabari(_ isi: KirimanKePonsel, tanda: String) {
        kabar[tanda] = Kabar(isi: isi, dibuat: .now)
        simpan(kabar, ke: .kabarTertunda)
        kirimAntrean()
    }

    // MARK: iPhone

    private func jangkauanBerubah(_ terjangkau: Bool) {
        ponselTerjangkau = terjangkau
        if terjangkau { kirimAntrean() }
    }

    private func terima(_ data: Data) {
        // Keadaan yang tidak dikenali tidak mengubah apa pun; salinan lama tetap dipakai.
        guard let baru = try? KirimanKeJam(data: data) else { return }
        let lama = kiriman
        kiriman = baru.melengkapi(lama)
        simpan(kiriman, ke: .kiriman)
        if case .menunggu(let id) = ajakanDibuka, let ajakan = kiriman.ajakan, ajakan.id == id {
            ajakanDibuka = .ada(ajakan)
        }
        guard kiriman.hapusSebelum != lama.hapusSebelum else { return }
        momen = berlaku(momen)
        simpanMomen()
        for nama in [Berkas.momen, .kabarTertunda, .kiriman] { laci?.buangSisihan(nama.rawValue) }
    }

    /// Dikirim ulang sampai iPhone mengakuinya. Kiriman ganda aman karena digabung menurut ID dan revisi.
    private func kirimAntrean() {
        for (tanda, satu) in kabar {
            kirim(satu.isi, tanda: tanda)
        }
        for satu in momen where belumDiakui.contains(satu.id) && satu.id != bisaDiurungkan {
            kirim(.momen(satu), tanda: Self.tanda(satu))
        }
    }

    private func kirim(_ isi: KirimanKePonsel, tanda: String) {
        // Isinya hanya tipe sederhana, jadi pengodean tidak gagal. Bila gagal, catatannya tetap di antrean.
        if let data = try? isi.data() { penghubung?.kirimCatatan(data, tanda: tanda) }
    }

    private func keluarkan(_ tanda: String) {
        if kabar.removeValue(forKey: tanda) != nil {
            simpan(kabar, ke: .kabarTertunda)
        } else if let satu = momen.first(where: { Self.tanda($0) == tanda }) {
            belumDiakui.remove(satu.id)
            simpan(belumDiakui, ke: .antrean)
        }
    }

    /// Tiap revisi punya tanda sendiri, supaya tanggapan yang menyusul tidak dianggap sudah sampai.
    private static func tanda(_ satu: Momen) -> String { "\(satu.id.uuidString)#\(satu.revisi)" }

    // MARK: Berkas

    private func muat() {
        kiriman = baca(KirimanKeJam.self, dari: .kiriman)?.melengkapi(kiriman) ?? kiriman
        let tersimpan = baca([Momen].self, dari: .momen) ?? []
        // Antrean yang tidak terbaca berarti belum ada yang pasti sampai, jadi semuanya dikirim ulang.
        let antrean = baca(Set<Momen.ID>.self, dari: .antrean) ?? Set(tersimpan.map(\.id))
        belumDiakui.formUnion(antrean)
        momen = berlaku(Riwayat.gabung(tersimpan, dengan: momen))
        if momen != tersimpan { simpanMomen() }

        let batas = Riwayat.batas(sekarang: .now)
        kabar = (baca([String: Kabar].self, dari: .kabarTertunda) ?? [:])
            .merging(kabar) { _, baru in baru }
            .filter { $0.value.dibuat >= batas }
    }

    private func berlaku(_ semua: [Momen]) -> [Momen] {
        Riwayat.pangkas(semua, sekarang: .now).filter { $0.waktu > kiriman.hapusSebelum ?? .distantPast }
    }

    /// Antrean ditulis lebih dulu. Bila aplikasi berhenti di antaranya, momennya tetap terkirim nanti.
    private func simpanMomen() {
        belumDiakui.formIntersection(momen.map(\.id))
        simpan(belumDiakui, ke: .antrean)
        simpan(momen, ke: .momen)
    }

    private func baca<Isi: Decodable>(_ jenis: Isi.Type, dari nama: Berkas) -> Isi? {
        laci?.baca(jenis, dari: nama.rawValue)
    }

    private func simpan(_ isi: some Encodable, ke nama: Berkas) {
        laci?.simpan(isi, ke: nama.rawValue)
    }
}
