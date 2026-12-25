import TeduhCore

extension PolaPribadi {
    /// Memakai penyambung kata, supaya "68–80" tidak terpotong di akhir baris.
    var rentang: String { "\(bawah)\u{2060}–\u{2060}\(atas)" }
}
