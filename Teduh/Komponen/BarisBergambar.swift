import SwiftUI
import TeduhCore

extension Aktivitas {
    var kartuBergambar: ImageResource {
        switch self {
        case .aturNapas: .kartuNapas
        case .amatiSekitar: .kartuSekitar
        }
    }

    fileprivate var langit: Color {
        switch self {
        case .aturNapas: Color(.langitNapas)
        case .amatiSekitar: Color(.langitSekitar)
        }
    }

    var gayaLencana: Lencana.Gaya {
        switch self {
        case .aturNapas: .lavender
        case .amatiSekitar: .aprikot
        }
    }
}

/// "Activity row" di Figma: karakter di kiri, teks, lalu tanda mulai karena baris ini langsung memulai latihan.
/// Pada teks sangat besar, gambar pindah ke atas supaya teks tidak terpotong.
struct BarisBergambar: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let aktivitas: Aktivitas
    let keterangan: [Text]

    var body: some View {
        if ukuranTeks.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 0) {
                GambarAktivitas(aktivitas: aktivitas, lebar: 182).frame(height: 110)
                TeksBaris(nama: aktivitas.nama, keterangan: keterangan).padding(16)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .clipShape(.rect(cornerRadius: 22))
            .kartu()
        } else {
            HStack(spacing: 4) {
                GambarAktivitas(aktivitas: aktivitas, lebar: 142).frame(width: 142)
                TeksBaris(nama: aktivitas.nama, keterangan: keterangan)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                TandaMulai()
            }
            .padding(.trailing, 10)
            .frame(minHeight: 86)
            .clipShape(.rect(cornerRadius: 22))
            .kartu()
        }
    }
}

/// Karakter tetap pada ukuran aslinya di dasar; hanya langitnya yang mengikuti tinggi baris.
private struct GambarAktivitas: View {
    let aktivitas: Aktivitas
    let lebar: CGFloat

    var body: some View {
        LinearGradient(
            stops: [
                .init(color: aktivitas.langit, location: 0),
                .init(color: aktivitas.langit.opacity(0.85), location: 0.55),
                .init(color: aktivitas.langit.opacity(0), location: 1),
            ],
            startPoint: .leading, endPoint: .trailing
        )
        .overlay(alignment: .bottomLeading) {
            Image(aktivitas.kartuBergambar).resizable().scaledToFit().frame(width: lebar)
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

private struct TeksBaris: View {
    let nama: LocalizedStringResource
    let keterangan: [Text]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(nama)
                .font(.headline)
                .foregroundStyle(Color(.teksUtama))
            ForEach(keterangan.indices, id: \.self) { indeks in
                keterangan[indeks]
                    .font(.subheadline)
                    .foregroundStyle(Color(.teksKedua))
            }
        }
        .multilineTextAlignment(.leading)
    }
}

struct TandaBuka: View {
    var body: some View {
        Image(.ikonChevronRight)
            .resizable()
            .frame(width: 20, height: 20)
            .tandaBulat()
    }
}

private struct TandaMulai: View {
    var body: some View {
        Image(systemName: "play.fill")
            .font(.system(size: 15))
            .tandaBulat()
    }
}

extension View {
    fileprivate func tandaBulat() -> some View {
        foregroundStyle(Color(.teksUtama))
            .frame(width: 42, height: 42)
            .background(Color(.lembut), in: .circle)
            .accessibilityHidden(true)
    }
}

/// "Small breaks still count." di Figma.
struct CatatanJedaKecil: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks

    var body: some View {
        Text("Jeda kecil tetap berarti.")
            .font(.callout.weight(.medium))
            .foregroundStyle(Color(.teksUtama))
            .frame(maxWidth: .infinity, minHeight: 77, alignment: .leading)
            .padding(.leading, 20)
            .padding(.trailing, ukuranTeks.isAccessibilitySize ? 20 : 150)
            .padding(.bottom, ukuranTeks.isAccessibilitySize ? 80 : 0)
            .background(alignment: .bottomTrailing) {
                Image(.jedaKecil).resizable().scaledToFit().frame(width: 353).accessibilityHidden(true)
            }
            .clipShape(.rect(cornerRadius: 22))
            .kartu()
    }
}
