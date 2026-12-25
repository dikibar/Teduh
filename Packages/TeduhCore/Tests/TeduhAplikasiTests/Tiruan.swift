import Foundation
import TeduhCore

@testable import TeduhAplikasi

struct GalatUji: Error {}

@MainActor
final class PenghubungTiruan: PenghubungPerangkat {
    var saatKonteks: (Data) -> Void = { _ in }
    var saatCatatan: (Data, String) -> Void = { _, _ in }
    var saatDiakui: (String) -> Void = { _ in }
    var saatAktif: () -> Void = {}
    var saatTerjangkau: (Bool) -> Void = { _ in }
    var saatTerpasang: (Bool) -> Void = { _ in }

    private(set) var konteks: [KirimanKeJam] = []
    private(set) var catatan: [(isi: KirimanKePonsel, tanda: String)] = []
    private(set) var diakui: [String] = []

    func mulai() {}
    func kirimKonteks(_ data: Data) { if let satu = try? KirimanKeJam(data: data) { konteks.append(satu) } }
    func kirimCatatan(_ data: Data, tanda: String) {
        if let isi = try? KirimanKePonsel(data: data) { catatan.append((isi, tanda)) }
    }
    func akui(_ tanda: String) { diakui.append(tanda) }

    func terima(_ isi: KirimanKePonsel, _ tanda: String) throws { saatCatatan(try isi.data(), tanda) }
    func bersihkan() { catatan = [] }
}

@MainActor
final class PembacaTiruan: PembacaDetak {
    var tersedia = true
    var isi: [SampelDetak] = []
    var galat: (any Error)?
    private(set) var pemantau: (@MainActor () async -> Void)?
    private(set) var rentang: [DateInterval] = []

    func mintaIzin() async throws { if let galat { throw galat } }
    func sampel(dalam satu: DateInterval) async throws -> [SampelDetak] {
        if let galat { throw galat }
        rentang.append(satu)
        return isi.filter { $0.waktu >= satu.start && $0.waktu <= satu.end }
    }
    func terbaru() async throws -> SampelDetak? {
        if let galat { throw galat }
        return isi.max { $0.waktu < $1.waktu }
    }
    func pantau(_ saatAdaSampel: @escaping @MainActor () async -> Void) { pemantau = saatAdaSampel }
    func berhentiMemantau() { pemantau = nil }
}

@MainActor
final class PenyampaiTiruan: PenyampaiAjakan {
    var izin = true
    var dimatikan = false
    var galat: (any Error)?
    var saatMenyampaikan: () -> Void = {}
    private(set) var terkirim: [Ajakan.ID] = []
    private(set) var jadwal: [Pengingat] = []

    func mintaIzin() async -> Bool { izin }
    func ditolak() async -> Bool { dimatikan }
    func jadwalkan(_ semua: [Pengingat]) { jadwal = semua }
    func sampaikan(_ id: Ajakan.ID) async throws {
        saatMenyampaikan()
        if let galat { throw galat }
        terkirim.append(id)
    }
}

/// Folder sungguhan, supaya kegagalan yang diuji adalah kegagalan berkas yang sebenarnya.
struct FolderUji {
    let alamat = FileManager.default.temporaryDirectory.appending(path: "teduh-\(UUID())")

    func berkas(_ nama: String) -> URL { alamat.appending(path: nama + ".json") }

    func tulis(_ isi: some Encodable, _ nama: String) throws {
        try FileManager.default.createDirectory(at: alamat, withIntermediateDirectories: true)
        try JSONEncoder().encode(isi).write(to: berkas(nama))
    }

    func baca<Isi: Decodable>(_ jenis: Isi.Type, _ nama: String) throws -> Isi {
        try JSONDecoder().decode(jenis, from: Data(contentsOf: berkas(nama)))
    }

    /// Meniru berkas yang belum bisa dibuka karena perangkat terkunci.
    func kunci(_ nama: String) throws {
        try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: berkas(nama).path)
    }

    func buka(_ nama: String) throws {
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: berkas(nama).path)
    }

    func bersihkan() { try? FileManager.default.removeItem(at: alamat) }
}

extension Jawaban {
    static func lengkap(_ ajakan: KesediaanAjakan = .boleh) -> Jawaban {
        var hasil = Jawaban()
        hasil.situasi = [.kerjaan]
        hasil.pengalaman = [.berdebar]
        hasil.napas = .nyaman
        hasil.bantuan = [.amati]
        hasil.waktuTenang = .tidakAda
        hasil.ajakan = ajakan
        return hasil
    }
}
