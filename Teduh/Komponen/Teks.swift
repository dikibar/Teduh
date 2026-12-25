import SwiftUI

extension View {
    /// Judul besar halaman, dibaca VoiceOver sebagai heading.
    func gayaJudul() -> some View {
        font(.title.bold())
            .foregroundStyle(Color(.teksUtama))
            .accessibilityAddTraits(.isHeader)
    }

    /// Kalimat pendukung di bawah judul atau di dalam kartu.
    func gayaKeterangan() -> some View {
        font(.subheadline).foregroundStyle(Color(.teksKedua))
    }
}

extension FormatStyle where Self == Date.FormatStyle {
    /// Contoh: Jumat, 25 Desember.
    static var hariTanggal: Date.FormatStyle { .dateTime.weekday(.wide).day().month(.wide) }
}
