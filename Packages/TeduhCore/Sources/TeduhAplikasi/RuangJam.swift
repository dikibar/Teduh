import Foundation
import Observation
import TeduhCore

/// Data di Apple Watch. Semua tindakan bekerja dari sini, tanpa menunggu iPhone.
@Observable
@MainActor
public final class RuangJam {
    /// Ajakan yang dibuka dari notifikasi.
    public enum AjakanDibuka: Identifiable, Hashable, Sendable {
        /// Ajakan dari detak yang penjelasannya belum tiba dari iPhone.
        case menunggu(Ajakan.ID)
        case ada(Ajakan)
        case jamPilihan
        case bekal(Bekal)

        public var id: String {
            switch self {
            case .menunggu(let id): id.uuidString
            case .ada(let ajakan): ajakan.id.uuidString
            case .jamPilihan: "jamPilihan"
            case .bekal(let bekal): bekal.id.uuidString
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
    /// Hanya yang dipilih pengguna untuk disimpan di Watch.
    public var bekal: [Bekal] { kiriman.bekal ?? [] }
    public var titipan: [Titipan] { kiriman.titipan ?? [] }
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

    /// Bekal yang sudah tidak ada di Watch tidak membuka apa pun.
    public func buka(_ asal: Pengingat.Asal) {
        switch asal {
        case .jamPilihan: ajakanDibuka = .jamPilihan
        case .bekal(let id): ajakanDibuka = bekal.first { $0.id == id }.map { .bekal($0) }
        }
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

    // MARK: Titipan

    /// - Returns: `nil` bila isinya kosong.
    public func titip(_ isi: String, buka: Date, pada kini: Date = .now) -> Titipan? {
        guard let satu = Titipan(isi: isi, dibuat: kini, buka: buka) else { return nil }
        ubah(satu.id, menjadi: satu)
        return satu
    }

    @discardableResult
    public func pindahkanKeBesok(_ satu: Titipan, pada kini: Date = .now) -> Titipan {
        let baru = satu.dipindahKeBesok(pada: kini)
        ubah(baru.id, menjadi: baru)
        return baru
    }

    public func selesaikan(_ satu: Titipan) { ubah(satu.id, menjadi: nil) }

    /// Langsung berlaku di sini. Kabar lama untuk titipan yang sama diganti, supaya isinya tidak kembali.
    private func ubah(_ id: Titipan.ID, menjadi baru: Titipan?) {
        kabar = kabar.filter { $0.value.isi.titipan != id }
        let isi: KirimanKePonsel = baru.map { .titipan($0) } ?? .titipanSelesai(id)
        kiriman.titipan = isi.diterapkan(pada: titipan)
        simpan(kiriman, ke: .kiriman)
        kabari(isi, tanda: "\(id.uuidString)#\(baru?.buka.timeIntervalSince1970 ?? 0)")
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
        // iPhone belum tahu perubahan yang masih mengantre di sini.
        kiriman.titipan = kabar.values.reduce(titipan) { $1.isi.diterapkan(pada: $0) }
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

extension KirimanKePonsel {
    fileprivate var titipan: Titipan.ID? {
        switch self {
        case .titipan(let satu): satu.id
        case .titipanSelesai(let id): id
        case .momen, .ajakan, .jeda: nil
        }
    }

    fileprivate func diterapkan(pada semua: [Titipan]) -> [Titipan] {
        guard let id = titipan else { return semua }
        let lain = semua.filter { $0.id != id }
        if case .titipan(let satu) = self { return lain + [satu] }
        return lain
    }
}
