import Foundation
import Observation
import TeduhCore

/// Yang membawa pengguna ke Teduh dari notifikasi.
public enum Undangan: Hashable, Sendable {
    case detak(Ajakan)
    case jamPilihan
    case bekal(Bekal)
}

/// Semua data pengguna di iPhone ini. Setiap perubahan langsung disimpan, lalu dikabarkan ke Watch.
@Observable
@MainActor
public final class RuangTeduh {
    public private(set) var momen: [Momen] = []
    public private(set) var pesan: [PesanDiri] = []
    public private(set) var orang: [OrangTepercaya] = []
    /// Tidak pernah dipakai untuk saran, ajakan, atau dikirim ke perangkat lain.
    public private(set) var jurnal: [Jurnal] = []
    public private(set) var titipan: [Titipan] = []
    public private(set) var bekal: [Bekal] = []
    public private(set) var jawaban = Jawaban()
    public private(set) var pengaturanAjakan = PengaturanAjakan()
    public private(set) var pengaturanNapas = PengaturanNapas()
    public private(set) var pengaturanBeranda = PengaturanBeranda()
    public private(set) var sudahDisambut = false
    /// Teduh terpasang di Apple Watch yang berpasangan. Bukan berarti sedang terjangkau.
    public private(set) var jamTerpasang = false
    /// Yang baru dibuka dari notifikasi dan belum ditampilkan.
    public private(set) var undangan: Undangan?
    private var catatanAjakan = CatatanAjakan()
    private var lebihSering: Set<Aktivitas> = []
    private var dikurangi: [Aktivitas: PenguranganSaran] = [:]
    /// Banyaknya tanggapan "membantu" saat tawaran terakhir ditolak.
    private var tawaranDitolak: [Aktivitas: Int] = [:]
    /// Riwayat sebelum waktu ini sudah dihapus, termasuk yang baru tiba dari Watch.
    @ObservationIgnored private var hapusSebelum: Date?

    /// Data simulasi tidak pernah disimpan atau dicampur dengan data nyata.
    public let asal: AsalMomen
    private let laci: Laci?
    @ObservationIgnored private let penghubung: (any PenghubungPerangkat)?
    /// Dipakai layanan ajakan untuk mulai atau berhenti memantau detak.
    @ObservationIgnored var saatPengaturanBerubah: () -> Void = {}

    private enum Berkas: String {
        case momen, pesan, orang, jurnal, jawaban, lebihSering, tawaranDitolak, hapusSebelum
        case ajakan, hariTanpaAjakan, pengaturanAjakan, pengaturanNapas, sudahDisambut
        case pengaturanBeranda, titipan, bekal, dikurangi
    }

    public init(laci: Laci, penghubung: (any PenghubungPerangkat)?) {
        asal = .manual
        self.laci = laci
        self.penghubung = penghubung
        muat()
        penghubung?.saatAktif = { [weak self] in self?.kabariJam() }
        penghubung?.saatTerpasang = { [weak self] in self?.jamTerpasang = $0 }
        penghubung?.saatCatatan = { [weak self] in self?.terima($0, tanda: $1) }
        penghubung?.mulai()
    }

    /// Hanya di memori, untuk galeri dan pratinjau.
    public init(
        contoh momen: [Momen], pesan: [PesanDiri] = [], jawaban: Jawaban = Jawaban(), ajakan: [Ajakan] = [],
        hariTanpaAjakan: [HariTanpaAjakan] = [], orang: [OrangTepercaya] = [], jurnal: [Jurnal] = [],
        detakMenyala: Bool = false, beranda: PengaturanBeranda = PengaturanBeranda(),
        titipan: [Titipan] = [], bekal: [Bekal] = []
    ) {
        asal = .simulasi
        laci = nil
        penghubung = nil
        self.momen = momen.filter { $0.asal == .simulasi }
        self.pesan = pesan
        self.orang = orang
        self.jurnal = jurnal
        self.jawaban = jawaban
        catatanAjakan = CatatanAjakan(ajakan: ajakan, tanpaAjakan: hariTanpaAjakan)
        pengaturanAjakan.detak = detakMenyala
        pengaturanBeranda = beranda
        self.titipan = titipan
        self.bekal = bekal
        sudahDisambut = true
        jamTerpasang = true
    }

    // MARK: Keadaan penyimpanan

    public var gagalMenyimpan: Bool { laci?.gagalMenyimpan ?? false }
    public var adaBerkasRusak: Bool { laci?.adaBerkasRusak ?? false }

    /// Dipanggil saat aplikasi dibuka lagi: menulis ulang yang gagal dan membuang yang lewat 30 hari.
    public func segarkan() {
        if laci?.cobaLagi() == true { muat() } else { pangkas() }
    }

    // MARK: Saran

    public var saran: [Aktivitas] { penyaran.urutan() }

    /// Saran pertama yang tidak membutuhkan Apple Watch.
    public var saranDiPonsel: Aktivitas { saran.first(where: \.bisaDiPonsel) ?? .amatiSekitar }

    public var tawaran: Tawaran? {
        Tawaran(momen: momen, lebihSering: lebihSering, ditolak: tawaranDitolak)
    }

    public func terima(_ tawaran: Tawaran) {
        lebihSering.insert(tawaran.aktivitas)
        simpan(lebihSering, ke: .lebihSering)
    }

    public func tolak(_ tawaran: Tawaran) {
        tawaranDitolak[tawaran.aktivitas] = tawaran.kali
        simpan(tawaranDitolak, ke: .tawaranDitolak)
    }

    private var penyaran: Penyaran {
        Penyaran(jawaban: jawaban, momen: momen, lebihSering: lebihSering, dikurangi: dikurangi)
    }

    /// `nil` berarti disarankan seperti biasa.
    public func kurangiSaran(_ aktivitas: Aktivitas, _ cara: PenguranganSaran?) {
        dikurangi[aktivitas] = cara
        simpan(dikurangi, ke: .dikurangi)
        guard cara != nil, lebihSering.remove(aktivitas) != nil else { return }
        simpan(lebihSering, ke: .lebihSering)
    }

    // MARK: Pilihan pengguna

    public func tandaiDisambut() {
        sudahDisambut = true
        simpan(sudahDisambut, ke: .sudahDisambut)
    }

    /// "Jangan dulu" langsung mematikan ajakan. Pengingat bekal tetap, karena waktunya dipilih untuk satu acara.
    public func simpan(_ baru: Jawaban) {
        jawaban = baru
        simpan(jawaban, ke: .jawaban)
        if baru.ajakan == .jangan {
            ubahPengaturan {
                $0.ajakDariDetak = false
                $0.jamPilihan?.menyala = false
            }
        } else {
            saatPengaturanBerubah()
        }
    }

    public func simpan(_ baru: PengaturanNapas) {
        pengaturanNapas = baru
        simpan(pengaturanNapas, ke: .pengaturanNapas)
    }

    public func simpan(_ baru: PengaturanBeranda) {
        pengaturanBeranda = baru
        simpan(pengaturanBeranda, ke: .pengaturanBeranda)
    }

    public func jedaAjakan(_ lama: LamaJeda, pada kini: Date = .now) {
        ubahPengaturan { $0.jeda(lama, dari: kini) }
    }

    public func akhiriJeda(pada kini: Date = .now) {
        ubahPengaturan { $0.akhiriJeda(pada: kini) }
    }

    /// Izin dari sistem. Yang benar-benar mengajak diatur terpisah.
    func aturNotifikasi(_ menyala: Bool) {
        ubahPengaturan { $0.notifikasi = menyala }
    }

    /// Tanpa data detak, tidak ada yang bisa menjadi alasan mengajak.
    func aturDetak(_ menyala: Bool) {
        ubahPengaturan {
            $0.detak = menyala
            if !menyala { $0.ajakDariDetak = false }
        }
    }

    func aturAjakanDetak(_ menyala: Bool) {
        if menyala { bersediaDiajak() }
        ubahPengaturan { $0.ajakDariDetak = menyala }
    }

    func atur(_ jam: JamPilihan) {
        if jam.menyala { bersediaDiajak() }
        ubahPengaturan { $0.jamPilihan = jam }
    }

    func aturPengingatBekal(_ menyala: Bool) {
        ubahPengaturan { $0.ingatkanBekal = menyala }
    }

    /// Menyalakan ajakan berarti bersedia diajak, jadi jawabannya ikut disesuaikan.
    private func bersediaDiajak() {
        guard jawaban.ajakan == .jangan else { return }
        jawaban.ajakan = .boleh
        simpan(jawaban, ke: .jawaban)
    }

    /// Tidak lewat `ubahPengaturan`, karena jadwal disusun sebagai akibat dari perubahan pengaturan.
    func catatJadwal(_ waktu: [Date], pada kini: Date) {
        let lama = pengaturanAjakan
        pengaturanAjakan.jadwalkan(waktu, pada: kini)
        if lama != pengaturanAjakan { simpan(pengaturanAjakan, ke: .pengaturanAjakan) }
    }

    @discardableResult
    private func ubahPengaturan(_ ubah: (inout PengaturanAjakan) -> Void) -> Bool {
        ubah(&pengaturanAjakan)
        let tersimpan = simpan(pengaturanAjakan, ke: .pengaturanAjakan)
        saatPengaturanBerubah()
        return tersimpan
    }

    // MARK: Ajakan

    public var ajakan: [Ajakan] { catatanAjakan.ajakan }
    public var hariTanpaAjakan: [HariTanpaAjakan] { catatanAjakan.tanpaAjakan }

    /// Angka lama tidak ditampilkan lagi setelah data detak dimatikan.
    public func bukaAjakan(_ id: Ajakan.ID) {
        ubahCatatan { $0.buka(id) }
        guard pengaturanAjakan.detak, let satu = ajakan.first(where: { $0.id == id }) else { return }
        undangan = .detak(satu)
    }

    public func bukaPengingat(_ asal: Pengingat.Asal) {
        switch asal {
        case .jamPilihan: undangan = .jamPilihan
        case .bekal(let id): undangan = bekal.first { $0.id == id }.map { .bekal($0) }
        }
    }

    public func tutupUndangan() { undangan = nil }

    public func nilaiWaktu(_ id: Ajakan.ID, _ ketepatan: KetepatanWaktu, pada kini: Date = .now) {
        ubahCatatan { $0.nilai(id, ketepatan, pada: kini) }
        hentikanBilaKurangPas()
    }

    /// Tiga kali kurang pas berarti ajakan dari detak berhenti sampai pengguna menyalakannya lagi.
    private func hentikanBilaKurangPas() {
        guard catatanAjakan.seringKurangPas, pengaturanAjakan.ajakDariDetak else { return }
        ubahPengaturan { $0.ajakDariDetak = false }
    }

    func penimbang(pola: PolaPribadi?) -> PenimbangAjakan {
        PenimbangAjakan(
            pengaturan: pengaturanAjakan, jawaban: jawaban, pola: pola, ajakan: ajakan,
            latihanTerakhir: Riwayat.latihanTerakhir(momen))
    }

    func catat(_ baru: Ajakan) {
        ubahPengaturan { $0.ingat(ajakan: [baru.waktu], pada: baru.waktu) }
        ubahCatatan { $0.catat(baru) }
    }

    func batalkan(_ satu: Ajakan) {
        ubahPengaturan { $0.lupakan(ajakan: satu.waktu) }
        ubahCatatan { $0.batalkan(satu.id) }
    }

    func catatLewat(_ alasan: AlasanLewat, pada kini: Date) {
        ubahCatatan { $0.lewat(alasan, pada: kini) }
    }

    @discardableResult
    private func ubahCatatan(_ ubah: (inout CatatanAjakan) -> Void) -> Bool {
        let lama = catatanAjakan
        ubah(&catatanAjakan)
        if lama.tanpaAjakan != catatanAjakan.tanpaAjakan {
            simpan(catatanAjakan.tanpaAjakan, ke: .hariTanpaAjakan)
        }
        if lama.ajakan == ajakan, laci?.tersimpan(Berkas.ajakan.rawValue) == true { return true }
        return simpan(ajakan, ke: .ajakan)
    }

    // MARK: Momen

    /// Dicatat begitu latihan berakhir, sebelum tanggapan, supaya tanggapan yang dilewati tidak menghilangkan sesi.
    public func catat(
        _ aktivitas: Aktivitas, mulai: Date, durasi: TimeInterval, status: StatusSesi
    ) -> Momen.ID {
        let baru = Momen(
            waktu: mulai, asal: asal, sesi: Sesi(aktivitas: aktivitas, status: status, durasi: durasi))
        gabung(baru)
        return baru.id
    }

    public func tanggapi(_ id: Momen.ID, _ respons: Respons) {
        guard var satu = momen.first(where: { $0.id == id }), satu.sesi != nil else { return }
        satu.sesi?.respons = respons
        satu.revisi += 1
        gabung(satu)
    }

    @discardableResult
    private func gabung(_ baru: Momen) -> Bool {
        momen = berlaku(Riwayat.gabung(momen, dengan: [baru]))
        return simpan(momen, ke: .momen)
    }

    private func berlaku(_ semua: [Momen]) -> [Momen] {
        Riwayat.pangkas(semua, sekarang: .now)
            .filter { $0.asal == asal && $0.waktu > hapusSebelum ?? .distantPast }
    }

    /// Yang tersisa hanya waktu, supaya batas ajakan tidak bisa dilewati dengan menghapus riwayat.
    public func hapusRiwayat(pada kini: Date = .now) {
        ubahPengaturan {
            $0.ingat(latihan: Riwayat.latihanTerakhir(momen), pada: kini)
            $0.ingat(ajakan: ajakan.map(\.waktu), pada: kini)
        }
        hapusSebelum = kini
        momen = []
        catatanAjakan = CatatanAjakan()
        simpan(hapusSebelum, ke: .hapusSebelum)
        simpan(momen, ke: .momen)
        simpan(catatanAjakan.ajakan, ke: .ajakan)
        simpan(catatanAjakan.tanpaAjakan, ke: .hariTanpaAjakan)
        for nama in [Berkas.momen, .ajakan, .hariTanpaAjakan] { laci?.buangSisihan(nama.rawValue) }
    }

    // MARK: Pesan untuk diri

    public func simpan(_ satu: PesanDiri) {
        if let letak = pesan.firstIndex(where: { $0.id == satu.id }) {
            pesan[letak] = satu
        } else {
            pesan.insert(satu, at: 0)
        }
        simpan(pesan, ke: .pesan)
    }

    public func hapus(_ satu: PesanDiri) {
        pesan.removeAll { $0.id == satu.id }
        simpan(pesan, ke: .pesan)
    }

    // MARK: Titipan, dihapus begitu selesai dibahas

    public func simpan(_ satu: Titipan) { gabung(satu) }

    @discardableResult
    private func gabung(_ satu: Titipan) -> Bool {
        if let letak = titipan.firstIndex(where: { $0.id == satu.id }) {
            titipan[letak] = satu
        } else {
            titipan.append(satu)
        }
        return simpan(titipan, ke: .titipan)
    }

    public func hapus(_ satu: Titipan) { hapusTitipan(satu.id) }

    @discardableResult
    private func hapusTitipan(_ id: Titipan.ID) -> Bool {
        titipan.removeAll { $0.id == id }
        return simpan(titipan, ke: .titipan)
    }

    // MARK: Bekal

    public func simpan(_ satu: Bekal) {
        if let letak = bekal.firstIndex(where: { $0.id == satu.id }) {
            bekal[letak] = satu
        } else {
            bekal.append(satu)
        }
        simpan(bekal, ke: .bekal)
        saatPengaturanBerubah()
    }

    public func hapus(_ satu: Bekal) {
        bekal.removeAll { $0.id == satu.id }
        simpan(bekal, ke: .bekal)
        saatPengaturanBerubah()
    }

    // MARK: Orang tepercaya

    public func simpan(_ satu: OrangTepercaya) {
        guard let satu = satu.dirapikan else { return }
        if let letak = orang.firstIndex(where: { $0.id == satu.id }) {
            orang[letak] = satu
        } else {
            orang.append(satu)
        }
        simpan(orang, ke: .orang)
    }

    public func hapus(_ satu: OrangTepercaya) {
        orang.removeAll { $0.id == satu.id }
        simpan(orang, ke: .orang)
    }

    // MARK: Jurnal, hanya yang dipilih untuk disimpan

    public func simpan(_ satu: Jurnal) {
        jurnal.insert(satu, at: 0)
        simpan(jurnal, ke: .jurnal)
    }

    public func hapus(_ satu: Jurnal) {
        jurnal.removeAll { $0.id == satu.id }
        simpan(jurnal, ke: .jurnal)
    }

    // MARK: Watch

    private func terima(_ data: Data, tanda: String) {
        // Kiriman yang tidak dikenali tidak diakui, jadi tetap menunggu di Watch.
        guard let kiriman = try? KirimanKePonsel(data: data) else { return }
        if terapkan(kiriman) { penghubung?.akui(tanda) }
    }

    /// - Returns: `true` bila hasilnya sudah pasti: tersimpan, atau memang tidak perlu disimpan.
    private func terapkan(_ kiriman: KirimanKePonsel) -> Bool {
        switch kiriman {
        case .momen(let satu):
            guard siap(.momen), siap(.hapusSebelum) else { return false }
            return gabung(satu)
        case .ajakan(let id, let ketepatan, let waktu):
            guard siap(.ajakan) else { return false }
            let tersimpan = ubahCatatan {
                $0.buka(id)
                if let ketepatan { $0.nilai(id, ketepatan, pada: waktu) }
            }
            hentikanBilaKurangPas()
            return tersimpan
        case .jeda(let lama, let sejak):
            guard siap(.pengaturanAjakan) else { return false }
            return ubahPengaturan { $0.jeda(lama, dari: sejak) }
        case .titipan(let satu):
            guard siap(.titipan) else { return false }
            return gabung(satu)
        case .titipanSelesai(let id):
            guard siap(.titipan) else { return false }
            return hapusTitipan(id)
        }
    }

    private func kabariJam() {
        // Tanpa waktu penghapusan, riwayat yang sudah dihapus bisa muncul lagi di Watch.
        guard let penghubung, siap(.hapusSebelum) else { return }
        let kiriman = KirimanKeJam(
            pesan: terbaca(.pesan) ? pesan : nil, saran: penyaran.urutan(di: Aktivitas.diWatch),
            hapusSebelum: hapusSebelum, ajakan: pengaturanAjakan.detak ? ajakan.first : nil,
            orang: terbaca(.orang) ? orang : nil, bekal: terbaca(.bekal) ? bekal : nil,
            titipan: terbaca(.titipan) ? titipan : nil)
        // Isinya hanya tipe sederhana, jadi pengodean tidak gagal. Keadaan berikutnya selalu dikirim utuh.
        if let data = try? kiriman.data() { penghubung.kirimKonteks(data) }
    }

    // MARK: Berkas

    private func muat() {
        hapusSebelum = [hapusSebelum, baca(Date.self, dari: .hapusSebelum)].compactMap { $0 }.max()
        pesan = baca([PesanDiri].self, dari: .pesan) ?? pesan
        orang = baca([OrangTepercaya].self, dari: .orang) ?? orang
        jurnal = baca([Jurnal].self, dari: .jurnal) ?? jurnal
        jawaban = baca(Jawaban.self, dari: .jawaban) ?? jawaban
        titipan = baca([Titipan].self, dari: .titipan) ?? titipan
        bekal = baca([Bekal].self, dari: .bekal) ?? bekal
        dikurangi = baca([Aktivitas: PenguranganSaran].self, dari: .dikurangi) ?? dikurangi
        lebihSering = baca(Set<Aktivitas>.self, dari: .lebihSering) ?? lebihSering
        tawaranDitolak = baca([Aktivitas: Int].self, dari: .tawaranDitolak) ?? tawaranDitolak
        catatanAjakan = CatatanAjakan(
            ajakan: baca([Ajakan].self, dari: .ajakan) ?? ajakan,
            tanpaAjakan: baca([HariTanpaAjakan].self, dari: .hariTanpaAjakan) ?? hariTanpaAjakan)
        pengaturanAjakan = baca(PengaturanAjakan.self, dari: .pengaturanAjakan) ?? pengaturanAjakan
        pengaturanNapas = baca(PengaturanNapas.self, dari: .pengaturanNapas) ?? pengaturanNapas
        pengaturanBeranda =
            baca(PengaturanBeranda.self, dari: .pengaturanBeranda) ?? pengaturanBeranda
        sudahDisambut = baca(Bool.self, dari: .sudahDisambut) ?? sudahDisambut
        // Yang tercatat selama berkasnya belum terbaca ikut digabung, lalu ditulis.
        let tersimpan = baca([Momen].self, dari: .momen) ?? []
        momen = berlaku(Riwayat.gabung(tersimpan, dengan: momen))
        if momen != tersimpan { simpan(momen, ke: .momen) }
        pangkas()
        saatPengaturanBerubah()
    }

    private func pangkas() {
        let sisa = berlaku(momen)
        if sisa != momen {
            momen = sisa
            simpan(momen, ke: .momen)
        }
        var catatan = catatanAjakan
        catatan.pangkas(sekarang: .now)
        if catatan != catatanAjakan { ubahCatatan { $0 = catatan } }
    }

    private func siap(_ nama: Berkas) -> Bool { laci?.siap(nama.rawValue) ?? false }
    private func terbaca(_ nama: Berkas) -> Bool { laci?.terbaca(nama.rawValue) ?? true }

    private func baca<Isi: Decodable>(_ jenis: Isi.Type, dari nama: Berkas) -> Isi? {
        laci?.baca(jenis, dari: nama.rawValue)
    }

    @discardableResult
    private func simpan(_ isi: some Encodable, ke nama: Berkas) -> Bool {
        let tersimpan = laci?.simpan(isi, ke: nama.rawValue) ?? false
        kabariJam()
        return tersimpan
    }
}
