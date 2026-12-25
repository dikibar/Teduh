import Foundation
import TeduhAplikasi
import TeduhCore

/// Merakit aplikasi. Satu untuk seluruh umurnya, juga saat sistem membangunkannya tanpa layar.
@MainActor
struct Inti {
    static let bersama = Inti()

    let ruang: RuangTeduh
    let layanan: LayananAjakan
    let tinjauan: TinjauanDetak
    private let penyampai = PenyampaiNotifikasi()

    private init() {
        let pembaca = PembacaHealthKit()
        ruang = RuangTeduh(laci: Laci(folder: Self.folder), penghubung: PenghubungWatch())
        tinjauan = TinjauanDetak(ruang: ruang, pembaca: pembaca)
        layanan = LayananAjakan(ruang: ruang, tinjauan: tinjauan, pembaca: pembaca, penyampai: penyampai)
        #if DEBUG
            if UserDefaults.standard.bool(forKey: "lewatiSambutan") { ruang.tandaiDisambut() }
        #endif
    }

    /// Pengamat HealthKit dan penerima notifikasi harus terpasang sebelum peluncuran selesai.
    func mulai() {
        penyampai.mulai { [ruang] tanda in
            switch tanda {
            case .ajakan(let id): ruang.bukaAjakan(id)
            case .pengingat(let asal): ruang.bukaPengingat(asal)
            }
        }
        layanan.mulai()
        #if DEBUG
            if UserDefaults.standard.bool(forKey: "kirimAjakan") { Task { await kirimContoh() } }
        #endif
    }

    private static var folder: URL {
        #if DEBUG
            // Uji selalu mulai dari penyimpanan kosong: `-dataBaru 1`.
            if UserDefaults.standard.bool(forKey: "dataBaru") {
                return .temporaryDirectory.appending(path: UUID().uuidString)
            }
        #endif
        return .applicationSupportDirectory.appending(path: "Teduh")
    }

    #if DEBUG
        /// Hanya dengan penyimpanan kosong, supaya data contoh tidak bercampur dengan data nyata.
        private func kirimContoh() async {
            guard UserDefaults.standard.bool(forKey: "dataBaru") else { return }
            ruang.simpan(Contoh.jawaban)
            await layanan.kirimContoh(
                Ajakan(
                    waktu: .now, waktuUkur: .now, bpm: 92, pola: PolaPribadi(bawah: 68, atas: 80),
                    aktivitas: .amatiSekitar))
        }
    #endif
}
