import SwiftUI

/// Akses data ditawarkan, tidak diwajibkan.
struct PersiapanView: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let izinkan: () -> Void
    let lanjutTanpaData: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Image(.karakterNapas)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 260)
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
                Text("Lihat detak di sekitar momenmu")
                    .font(.title.bold())
                Text(
                    "Teduh bisa membaca detak jantung dari Apple Health dan menampilkannya di sekitar waktu yang kamu tandai. Angkanya tertutup sampai kamu membukanya."
                )
                Text("Latihan dan penanda di Apple Watch tetap berfungsi tanpa akses ini.")
                    .foregroundStyle(Color(.teksKedua))
                // Pada teks sangat besar, tombol ikut tergulir supaya penjelasan tidak terdesak.
                if ukuranTeks.isAccessibilitySize {
                    TombolPersiapan(izinkan: izinkan, lanjutTanpaData: lanjutTanpaData)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
        .background { LatarAwan() }
        .safeAreaInset(edge: .bottom) {
            if !ukuranTeks.isAccessibilitySize {
                TombolPersiapan(izinkan: izinkan, lanjutTanpaData: lanjutTanpaData)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color(.latarTeduh))
            }
        }
    }
}

private struct TombolPersiapan: View {
    let izinkan: () -> Void
    let lanjutTanpaData: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            Button("Pilih data yang dibaca", action: izinkan).buttonStyle(.pilTinta)
            Button("Lanjut tanpa data", action: lanjutTanpaData).buttonStyle(.pilGaris)
        }
    }
}
