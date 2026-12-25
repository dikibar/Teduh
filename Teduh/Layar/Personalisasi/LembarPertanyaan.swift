import SwiftUI
import TeduhCore

/// Judul, pilihan, dan catatan. Dipakai saat pertama kali bertanya maupun saat mengubah jawaban.
struct LembarPertanyaan<Bawah: View>: View {
    let pertanyaan: Jawaban.Pertanyaan
    @Binding var jawaban: Jawaban
    var diProfil = false
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    @ViewBuilder let bawah: Bawah

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(pertanyaan.judul)
                            .gayaJudul()
                        Text(pertanyaan.keterangan)
                            .gayaKeterangan()
                    }
                    .padding(.horizontal, 8)
                    IsiPertanyaan(pertanyaan: pertanyaan, jawaban: $jawaban)
                    if ukuranTeks.isAccessibilitySize { catatan }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 16) {
                // Pada teks sangat besar, catatan ikut tergulir supaya pilihannya tetap terlihat.
                if !ukuranTeks.isAccessibilitySize { catatan }
                bawah
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 8)
        }
        .background(Color(.latarTeduh))
    }

    private var catatan: some View {
        KartuCatatan(
            tokoh: pertanyaan.tokoh,
            teks: Text(pertanyaan.catatan(ajakan: jawaban.ajakan, diProfil: diProfil)))
    }
}
