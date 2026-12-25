import SwiftUI

/// Judul dan keterangan rata tengah di bawah karakter.
struct JudulTengah: View {
    let judul: Text
    let keterangan: Text

    var body: some View {
        VStack(spacing: 6) {
            judul
                .gayaJudul()
            keterangan.gayaKeterangan()
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 8)
    }
}
