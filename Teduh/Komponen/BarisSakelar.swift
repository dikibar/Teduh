import SwiftUI

struct BarisSakelar: View {
    let gambar: ImageResource
    let judul: LocalizedStringKey
    let keterangan: Text
    @Binding var menyala: Bool

    var body: some View {
        Toggle(isOn: $menyala) {
            HStack(spacing: 14) {
                Lencana(gambar: Image(gambar), gaya: .lavender)
                VStack(alignment: .leading, spacing: 2) {
                    Text(judul)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(Color(.teksUtama))
                    keterangan
                        .font(.subheadline)
                        .foregroundStyle(Color(.teksKedua))
                }
            }
        }
        .tint(Color(.sakelar))
        .padding(.leading, 14)
        .padding(.trailing, 16)
        .padding(.vertical, 12)
        .kartu()
    }
}

extension View {
    /// Dipakai di setiap tempat yang menyalakan data detak.
    func peringatanDetakGagal(_ tampil: Binding<Bool>, sesudah: @escaping () -> Void = {}) -> some View {
        alert("Data detak belum bisa dinyalakan", isPresented: tampil) {
            Button("Mengerti", action: sesudah)
        } message: {
            Text("Apple Health belum bisa dibuka. Kamu bisa mencobanya lagi nanti di Profil.")
        }
    }
}
