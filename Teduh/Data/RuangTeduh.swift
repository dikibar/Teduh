import Foundation
import Observation
import TeduhCore

/// Semua data pengguna di iPhone ini. Setiap perubahan langsung disimpan.
@Observable
@MainActor
final class RuangTeduh {
    private(set) var momen: [Momen] = []
    private(set) var pesan: [PesanDiri] = []
    private(set) var orang: [OrangTepercaya] = []
    /// Tidak pernah dipakai untuk saran, ajakan, atau dikirim ke perangkat lain.
    private(set) var jurnal: [Jurnal] = []
    var jawaban = Jawaban() { didSet { simpan(jawaban, ke: .jawaban) } }
    private(set) var lebihSering: Set<Aktivitas> = []
    let laci: Laci?
    private(set) var ajakan: [Ajakan] = []
    private(set) var hariTanpaAjakan: [HariTanpaAjakan] = []
    var pengaturanAjakan = PengaturanAjakan() { didSet { simpan(pengaturanAjakan, ke: .pengaturanAjakan) } }
    var sudahDisambut = false { didSet { simpan(sudahDisambut, ke: .sudahDisambut) } }
    /// Banyaknya tanggapan "membantu" saat tawaran terakhir ditolak.
    private(set) var tawaranDitolak: [Aktivitas: Int] = [:]
    /// Ajakan yang baru dibuka dari notifikasi.
    var ajakanTerbuka: Ajakan?

    /// Data simulasi tidak pernah disimpan atau dicampur dengan data nyata.
    let asal: AsalMomen
    @ObservationIgnored private let penghubung: Penghubung?
    /// Riwayat sebelum waktu ini sudah dihapus, termasuk yang baru tiba dari Watch.
    @ObservationIgnored private var hapusSebelum: Date?

    private enum Berkas: String {
        case momen, pesan, jawaban, lebihSering, hapusSebelum, ajakan, hariTanpaAjakan, pengaturanAjakan,
            sudahDisambut
        case tawaranDitolak, orang, jurnal
    }

    init(laci: Laci) {
        asal = .manual
        self.laci = laci
        penghubung = Penghubung()
        muat()
        penghubung?.saatAktif = { [weak self] in self?.kabariJam() }
        penghubung?.saatCatatan = { [weak self] data in
            if let kiriman = try? KirimanKePonsel(data: data) { self?.terima(kiriman) }
        }
        penghubung?.mulai()
    }

    private func muat() {
        // Yang sudah ada di memori ikut digabung, bila berkasnya baru terbaca setelah iPhone dibuka.
        momen = Riwayat.pangkas(
            Riwayat.gabung(baca([Momen].self, dari: .momen) ?? [], dengan: momen), sekarang: .now)
        pesan = baca([PesanDiri].self, dari: .pesan) ?? pesan
        orang = baca([OrangTepercaya].self, dari: .orang) ?? orang
        jurnal = baca([Jurnal].self, dari: .jurnal) ?? jurnal
        jawaban = baca(Jawaban.self, dari: .jawaban) ?? jawaban
        lebihSering = baca(Set<Aktivitas>.self, dari: .lebihSering) ?? lebihSering
        hapusSebelum = baca(Date.self, dari: .hapusSebelum) ?? hapusSebelum
        ajakan = baca([Ajakan].self, dari: .ajakan) ?? ajakan
        hariTanpaAjakan = baca([HariTanpaAjakan].self, dari: .hariTanpaAjakan) ?? hariTanpaAjakan
        pengaturanAjakan = baca(PengaturanAjakan.self, dari: .pengaturanAjakan) ?? pengaturanAjakan
        sudahDisambut = baca(Bool.self, dari: .sudahDisambut) ?? sudahDisambut
        tawaranDitolak = baca([Aktivitas: Int].self, dari: .tawaranDitolak) ?? tawaranDitolak
        pangkasRiwayat()
    }

    /// Dipanggil saat aplikasi dibuka lagi: menulis ulang yang gagal dan membuang yang lewat 30 hari.
    func segarkan() {
        if laci?.cobaLagi() == true { muat() } else { pangkasRiwayat() }
    }

    private func pangkasRiwayat() {
        let batas = Date.now.addingTimeInterval(-Double(Riwayat.lama) * 86400)
        if momen.contains(where: { $0.waktu < batas }) {
            momen.removeAll { $0.waktu < batas }
            simpan(momen, ke: .momen)
        }
        if ajakan.contains(where: { $0.waktu < batas }) {
            ajakan.removeAll { $0.waktu < batas }
            simpan(ajakan, ke: .ajakan)
        }
        if hariTanpaAjakan.contains(where: { $0.waktu < batas }) {
            hariTanpaAjakan.removeAll { $0.waktu < batas }
            simpan(hariTanpaAjakan, ke: .hariTanpaAjakan)
        }
    }

    /// Hanya di memori, untuk galeri dan pratinjau.
    init(
        contoh momen: [Momen], pesan: [PesanDiri] = [], jawaban: Jawaban = Jawaban(), ajakan: [Ajakan] = [],
        hariTanpaAjakan: [HariTanpaAjakan] = [], orang: [OrangTepercaya] = [], jurnal: [Jurnal] = []
    ) {
        asal = .simulasi
        laci = nil
        penghubung = nil
        self.momen = momen.filter { $0.asal == .simulasi }
        self.pesan = pesan
        self.orang = orang
        self.jurnal = jurnal
        self.jawaban = jawaban
        self.ajakan = ajakan
        self.hariTanpaAjakan = hariTanpaAjakan
        sudahDisambut = true
    }

    static func utama() -> RuangTeduh {
        var folder = URL.applicationSupportDirectory.appending(path: "Teduh")
        #if DEBUG
            // Uji selalu mulai dari penyimpanan kosong: `-dataBaru 1`.
            if UserDefaults.standard.bool(forKey: "dataBaru") {
                folder = .temporaryDirectory.appending(path: UUID().uuidString)
            }
        #endif
        let ruang = RuangTeduh(laci: Laci(folder: folder))
        #if DEBUG
            if UserDefaults.standard.bool(forKey: "lewatiSambutan") { ruang.sudahDisambut = true }
        #endif
        return ruang
    }

    // MARK: Saran

    var saran: [Aktivitas] {
        Penyaran(jawaban: jawaban, momen: momen, lebihSering: lebihSering).urutan(di: Aktivitas.tersedia)
    }

    func seringkan(_ aktivitas: Aktivitas) {
        lebihSering.insert(aktivitas)
        simpan(lebihSering, ke: .lebihSering)
    }

    /// Latihan yang layak ditawarkan lebih sering. Setelah ditolak, baru ditawarkan lagi sesudah tiga tanggapan baru.
    var tawaran: (aktivitas: Aktivitas, kali: Int)? {
        let ditolak = Set(
            tawaranDitolak.filter { satu, saat in
                momen.count { $0.sesi?.aktivitas == satu && $0.sesi?.respons == .membantu } < saat + 3
            }.keys)
        return Riwayat.palingMembantu(momen, selain: lebihSering.union(ditolak))
    }

    func tolakTawaran(_ aktivitas: Aktivitas, kali: Int) {
        tawaranDitolak[aktivitas] = kali
        simpan(tawaranDitolak, ke: .tawaranDitolak)
    }

    // MARK: Ajakan

    var penimbang: PenimbangAjakan {
        PenimbangAjakan(
            pengaturan: pengaturanAjakan, kesediaan: jawaban.ajakan, waktuTenang: jawaban.waktuTenang,
            pola: nil,
            ajakan: ajakan, latihanTerakhir: Riwayat.latihanTerakhir(momen))
    }

    func catat(_ baru: Ajakan) {
        ajakan.insert(baru, at: 0)
        pengaturanAjakan.ajakanTerakhir = baru.waktu
        hariTanpaAjakan.removeAll { Calendar.teduh.isDate($0.waktu, inSameDayAs: baru.waktu) }
        simpan(hariTanpaAjakan, ke: .hariTanpaAjakan)
        simpan(ajakan, ke: .ajakan)
    }

    /// Hanya alasan terakhir di setiap hari yang disimpan, tanpa angkanya.
    func catatLewat(_ alasan: AlasanLewat, pada kini: Date = .now) {
        guard alasan != .mati, alasan != .sudahAda,
            // Hari yang sudah ada ajakannya tidak ikut ditulis "tidak ada ajakan".
            !ajakan.contains(where: { Calendar.teduh.isDate($0.waktu, inSameDayAs: kini) })
        else { return }
        hariTanpaAjakan.removeAll {
            Calendar.teduh.isDate($0.waktu, inSameDayAs: kini)
                || $0.waktu < kini.addingTimeInterval(-30 * 86400)
        }
        hariTanpaAjakan.insert(HariTanpaAjakan(waktu: kini, alasan: alasan), at: 0)
        simpan(hariTanpaAjakan, ke: .hariTanpaAjakan)
    }

    func bukaAjakan(_ id: Ajakan.ID) {
        ubahAjakan(id) { $0.dibuka = true }
        // Angka lama tidak ditampilkan lagi setelah data detak dimatikan.
        if pengaturanAjakan.detak { ajakanTerbuka = ajakan.first { $0.id == id } }
    }

    func nilaiWaktu(_ id: Ajakan.ID, _ ketepatan: KetepatanWaktu) {
        ubahAjakan(id) { $0.ketepatan = ketepatan }
    }

    private func ubahAjakan(_ id: Ajakan.ID, _ ubah: (inout Ajakan) -> Void) {
        guard let letak = ajakan.firstIndex(where: { $0.id == id }) else { return }
        ubah(&ajakan[letak])
        simpan(ajakan, ke: .ajakan)
    }

    private func terima(_ kiriman: KirimanKePonsel) {
        switch kiriman {
        case .momen(let satu): gabung([satu])
        case .ajakan(let id, let ketepatan):
            ubahAjakan(id) {
                $0.dibuka = true
                if let ketepatan { $0.ketepatan = ketepatan }
            }
        case .jeda(let lama, let sejak): pengaturanAjakan.jeda(lama, dari: sejak)
        }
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
        pengaturanAjakan.latihanTerakhir = Riwayat.latihanTerakhir(momen)
        hapusSebelum = .now
        momen = []
        ajakan = []
        hariTanpaAjakan = []
        simpan(hapusSebelum, ke: .hapusSebelum)
        simpan(ajakan, ke: .ajakan)
        simpan(hariTanpaAjakan, ke: .hariTanpaAjakan)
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

    // MARK: Orang tepercaya

    func simpan(_ satu: OrangTepercaya) {
        if let letak = orang.firstIndex(where: { $0.id == satu.id }) {
            orang[letak] = satu
        } else {
            orang.append(satu)
        }
        simpan(orang, ke: .orang)
    }

    func hapus(_ satu: OrangTepercaya) {
        orang.removeAll { $0.id == satu.id }
        simpan(orang, ke: .orang)
    }

    // MARK: Jurnal, hanya yang dipilih untuk disimpan

    func simpan(_ satu: Jurnal) {
        jurnal.insert(satu, at: 0)
        simpan(jurnal, ke: .jurnal)
    }

    func hapus(_ satu: Jurnal) {
        jurnal.removeAll { $0.id == satu.id }
        simpan(jurnal, ke: .jurnal)
    }

    // MARK: Berkas

    private func baca<Isi: Decodable>(_ jenis: Isi.Type, dari nama: Berkas) -> Isi? {
        laci?.baca(jenis, dari: nama.rawValue)
    }

    private func kabariJam() {
        let kiriman = KirimanKeJam(
            pesan: laci?.terbaca(Berkas.pesan.rawValue) == false ? nil : pesan,
            saran: Penyaran(jawaban: jawaban, momen: momen, lebihSering: lebihSering).urutan(
                di: Aktivitas.diWatch),
            hapusSebelum: hapusSebelum, ajakan: pengaturanAjakan.detak ? ajakan.first : nil,
            orang: laci?.terbaca(Berkas.orang.rawValue) == false ? nil : orang)
        if let data = try? kiriman.data() { penghubung?.kirimKonteks(data) }
    }

    private func simpan(_ isi: some Encodable, ke nama: Berkas) {
        laci?.simpan(isi, ke: nama.rawValue)
        kabariJam()
    }
}

extension Aktivitas {
    static let tersedia: [Aktivitas] = allCases
}
