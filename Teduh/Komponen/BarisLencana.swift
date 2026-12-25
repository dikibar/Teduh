import SwiftUI

/// "Row" di Figma: lencana, judul, keterangan, lalu sesuatu di ujung kanan.
struct BarisLencana<Kanan: View>: View {
    let gambar: ImageResource
    var gaya = Lencana.Gaya.lavender
    let judul: Text
    var keterangan: Text?
    @ViewBuilder let kanan: Kanan

    var body: some View {
        HStack(spacing: 14) {
            Lencana(gambar: Image(gambar), gaya: gaya)
            VStack(alignment: .leading, spacing: 2) {
                judul
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Color(.teksUtama))
                keterangan?
                    .font(.subheadline)
                    .foregroundStyle(Color(.teksKedua))
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            kanan
        }
        .padding(.leading, 14)
        .padding(.trailing, 16)
        .padding(.vertical, 12)
        .kartu()
        .contentShape(.rect(cornerRadius: 22))
    }
}

extension BarisLencana where Kanan == EmptyView {
    init(gambar: ImageResource, gaya: Lencana.Gaya = .lavender, judul: Text, keterangan: Text? = nil) {
        self.init(gambar: gambar, gaya: gaya, judul: judul, keterangan: keterangan) { EmptyView() }
    }
}

/// Kartu keterangan dengan karakter kecil di kiri.
struct KartuCatatan: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let tokoh: ImageResource
    let teks: Text

    var body: some View {
        HStack(spacing: 16) {
            if !ukuranTeks.isAccessibilitySize {
                Image(tokoh).resizable().scaledToFit().frame(width: 66, height: 60).accessibilityHidden(true)
            }
            teks
                .font(.subheadline)
                .foregroundStyle(Color(.teksKedua))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .kartu(radius: 24)
    }
}
