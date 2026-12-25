import SwiftUI

struct GambarPeta: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let gambar: ImageResource

    var body: some View {
        if !ukuranTeks.isAccessibilitySize {
            // Hanya ilustrasi, bukan lokasi pengguna.
            Image(gambar).resizable().scaledToFit().clipShape(.rect(cornerRadius: Ukuran.radiusBesar))
                .accessibilityHidden(
                    true)
        }
    }
}
