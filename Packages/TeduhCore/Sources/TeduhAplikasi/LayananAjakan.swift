import Foundation
import Observation
import TeduhCore

/// Menghubungkan sampel baru, aturan ajakan, dan notifikasi. Tidak berbuat apa pun sampai kedua sakelar menyala.
@Observable
@MainActor
public final class LayananAjakan {
    public enum HasilIzin: Sendable {
        case berhasil
        /// Hanya bisa diubah pengguna di Pengaturan iPhone.
        case ditolakSistem
        /// Ajakan mati sampai semua pertanyaan dijawab.
        case belumLengkap
    }

    private let ruang: RuangTeduh
    private let tinjauan: TinjauanDetak
    @ObservationIgnored private let pembaca: any PembacaDetak
    @ObservationIgnored private let penyampai: any PenyampaiAjakan
    @ObservationIgnored private var memantau = false
    @ObservationIgnored private var sedangMemeriksa = false

    public init(
        ruang: RuangTeduh, tinjauan: TinjauanDetak, pembaca: any PembacaDetak,
        penyampai: any PenyampaiAjakan
    ) {
        self.ruang = ruang
        self.tinjauan = tinjauan
        self.pembaca = pembaca
        self.penyampai = penyampai
    }

    /// Dipanggil saat aplikasi diluncurkan, juga bila sistem membangunkannya di latar.
    public func mulai() {
        ruang.saatPengaturanBerubah = { [weak self] in self?.perbaruiPemantauan() }
        perbaruiPemantauan()
    }

    // MARK: Izin, hanya sesudah pengguna menyalakan sakelarnya

    @discardableResult
    public func ubahNotifikasi(_ menyala: Bool) async -> HasilIzin {
        guard menyala else {
            ruang.aturNotifikasi(false)
            return .berhasil
        }
        guard ruang.jawaban.lengkap else { return .belumLengkap }
        let diizinkan = await penyampai.mintaIzin()
        ruang.aturNotifikasi(diizinkan)
        return diizinkan ? .berhasil : .ditolakSistem
    }

    /// - Returns: `false` bila Apple Health tidak bisa diminta. Apple tidak memberi tahu bila pengguna menolak.
    @discardableResult
    public func ubahDetak(_ menyala: Bool) async -> Bool {
        guard menyala else {
            ruang.aturDetak(false)
            return true
        }
        guard pembaca.tersedia, (try? await pembaca.mintaIzin()) != nil else {
            ruang.aturDetak(false)
            return false
        }
        ruang.aturDetak(true)
        return true
    }

    /// Izin bisa dicabut dari Pengaturan iPhone kapan saja.
    public func cocokkanIzin() async {
        guard ruang.pengaturanAjakan.notifikasi, await penyampai.ditolak() else { return }
        ruang.aturNotifikasi(false)
    }

    // MARK: Sampel baru

    private func perbaruiPemantauan() {
        let perlu =
            pembaca.tersedia && ruang.pengaturanAjakan.notifikasi && ruang.pengaturanAjakan.detak
        guard perlu != memantau else { return }
        memantau = perlu
        if perlu {
            pembaca.pantau { [weak self] in await self?.periksa() }
        } else {
            pembaca.berhentiMemantau()
        }
    }

    func periksa(pada kini: Date = .now) async {
        guard !sedangMemeriksa else { return }
        sedangMemeriksa = true
        defer { sedangMemeriksa = false }
        await cocokkanIzin()
        // Gagal membaca berarti tidak ada alasan untuk mengajak. Sampel berikutnya memeriksa lagi.
        guard let sampel = try? await pembaca.terbaru() else { return }

        // Riwayat 30 hari hanya dibaca bila syarat lain sudah terpenuhi.
        if case .lewati(let alasan) = ruang.penimbang(pola: nil).timbang(sampel, pada: kini),
            alasan != .polaBelumCukup
        {
            return ruang.catatLewat(alasan, pada: kini)
        }
        // Tanpa pola, penimbang memutuskan untuk tidak mengajak.
        let pola = try? await tinjauan.pola(pada: kini)
        // Penimbang disusun ulang, karena jeda atau sakelar bisa berubah selama riwayat dibaca.
        switch ruang.penimbang(pola: pola).timbang(sampel, pada: kini) {
        case .lewati(let alasan): ruang.catatLewat(alasan, pada: kini)
        case .ajak(let bpm, let waktuUkur, let pola):
            guard let aktivitas = ruang.saran.first else { return }
            await ajak(Ajakan(waktu: kini, waktuUkur: waktuUkur, bpm: bpm, pola: pola, aktivitas: aktivitas))
        }
    }

    /// Dicatat lebih dulu. Bila aplikasi dihentikan di tengah jalan, tidak muncul ajakan kedua.
    private func ajak(_ ajakan: Ajakan) async {
        ruang.catat(ajakan)
        do {
            try await penyampai.sampaikan(ajakan.id)
        } catch {
            ruang.batalkan(ajakan)
        }
    }

    #if DEBUG
        /// Untuk uji: melewati Apple Health, tetapi memakai notifikasi yang sama.
        public func kirimContoh(_ ajakan: Ajakan) async {
            guard await ubahNotifikasi(true) == .berhasil else { return }
            ruang.aturDetak(true)
            await ajak(ajakan)
        }
    #endif
}
