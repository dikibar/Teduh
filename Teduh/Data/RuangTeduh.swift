import Foundation
import Observation
import TeduhCore

/// Semua data pengguna di iPhone ini. Setiap perubahan langsung disimpan.
@Observable
@MainActor
final class RuangTeduh {
    private(set) var momen: [Momen] = []
    private(set) var pesan: [PesanDiri] = []
    var jawaban = Jawaban() { didSet { simpan(jawaban, ke: .jawaban) } }
    private(set) var lebihSering: Set<Aktivitas> = []
    let laci: Laci?

    /// Data simulasi tidak pernah disimpan atau dicampur dengan data nyata.
    let asal: AsalMomen
    @ObservationIgnored private let penghubung: Penghubung?
    /// Riwayat sebelum waktu ini sudah dihapus, termasuk yang baru tiba dari Watch.
    @ObservationIgnored private var hapusSebelum: Date?

    private enum Berkas: String {
        case momen, pesan, jawaban, lebihSering, hapusSebelum
    }

    init(laci: Laci) {
        asal = .manual
        self.laci = laci
        penghubung = Penghubung()
        momen = Riwayat.pangkas(baca([Momen].self, dari: .momen) ?? [], sekarang: .now)
        pesan = baca([PesanDiri].self, dari: .pesan) ?? []
        jawaban = baca(Jawaban.self, dari: .jawaban) ?? Jawaban()
        lebihSering = baca(Set<Aktivitas>.self, dari: .lebihSering) ?? []
        hapusSebelum = baca(Date.self, dari: .hapusSebelum)
        penghubung?.saatAktif = { [weak self] in self?.kabariJam() }
        penghubung?.saatCatatan = { [weak self] data in
            guard let satu = try? JSONDecoder().decode(Momen.self, from: data) else { return }
            self?.gabung([satu])
        }
        penghubung?.mulai()
    }

    /// Hanya di memori, untuk galeri dan pratinjau.
    init(contoh momen: [Momen], pesan: [PesanDiri] = [], jawaban: Jawaban = Jawaban()) {
        asal = .simulasi
        laci = nil
        penghubung = nil
        self.momen = momen.filter { $0.asal == .simulasi }
        self.pesan = pesan
        self.jawaban = jawaban
    }

    static func utama() -> RuangTeduh {
        var folder = URL.applicationSupportDirectory.appending(path: "Teduh")
        #if DEBUG
            // Uji selalu mulai dari penyimpanan kosong: `-dataBaru 1`.
            if UserDefaults.standard.bool(forKey: "dataBaru") {
                folder = .temporaryDirectory.appending(path: UUID().uuidString)
            }
        #endif
        return RuangTeduh(laci: Laci(folder: folder))
    }

    // MARK: Saran

    var saran: [Aktivitas] {
        Penyaran(jawaban: jawaban, momen: momen, lebihSering: lebihSering).urutan(di: Aktivitas.tersedia)
    }

    func seringkan(_ aktivitas: Aktivitas) {
        lebihSering.insert(aktivitas)
        simpan(lebihSering, ke: .lebihSering)
    }

    // MARK: Momen

    /// Dicatat begitu latihan berakhir, sebelum tanggapan, supaya tanggapan yang dilewati tidak menghilangkan sesi.
    func catat(_ aktivitas: Aktivitas, mulai: Date, durasi: TimeInterval, status: StatusSesi) -> Momen.ID {
        let baru = Momen(
            waktu: mulai, asal: asal, sesi: Sesi(aktivitas: aktivitas, status: status, durasi: durasi))
        gabung([baru])
        return baru.id
    }

    func tanggapi(_ id: Momen.ID, _ respons: Respons) {
        guard var satu = momen.first(where: { $0.id == id }), satu.sesi != nil else { return }
        satu.sesi?.respons = respons
        satu.revisi += 1
        gabung([satu])
    }

    func gabung(_ baru: [Momen]) {
        momen = Riwayat.pangkas(
            Riwayat.gabung(momen, dengan: baru.filter(berlaku)), sekarang: .now)
        simpan(momen, ke: .momen)
    }

    private func berlaku(_ satu: Momen) -> Bool {
        satu.asal == asal && satu.waktu > (hapusSebelum ?? .distantPast)
    }

    func hapusRiwayat() {
        hapusSebelum = .now
        momen = []
        simpan(hapusSebelum, ke: .hapusSebelum)
        simpan(momen, ke: .momen)
    }

    // MARK: Pesan untuk diri

    func simpan(_ satu: PesanDiri) {
        if let letak = pesan.firstIndex(where: { $0.id == satu.id }) {
            pesan[letak] = satu
        } else {
            pesan.insert(satu, at: 0)
        }
        simpan(pesan, ke: .pesan)
    }

    func hapus(_ satu: PesanDiri) {
        pesan.removeAll { $0.id == satu.id }
        simpan(pesan, ke: .pesan)
    }

    // MARK: Berkas

    private func baca<Isi: Decodable>(_ jenis: Isi.Type, dari nama: Berkas) -> Isi? {
        laci?.baca(jenis, dari: nama.rawValue)
    }

    private func kabariJam() {
        let kiriman = KirimanKeJam(
            pesan: pesan,
            saran: Penyaran(jawaban: jawaban, momen: momen, lebihSering: lebihSering).urutan(
                di: Aktivitas.diWatch),
            hapusSebelum: hapusSebelum)
        if let data = try? kiriman.data() { penghubung?.kirimKonteks(data) }
    }

    private func simpan(_ isi: some Encodable, ke nama: Berkas) {
        laci?.simpan(isi, ke: nama.rawValue)
        kabariJam()
    }
}

extension Aktivitas {
    /// Latihan yang alurnya sudah selesai dibuat.
    static let tersedia: [Aktivitas] = allCases.filter { $0 != .orangTepercaya && $0 != .jurnal }
}
