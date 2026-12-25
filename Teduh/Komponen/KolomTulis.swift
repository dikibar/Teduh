import SwiftUI

/// Kolom isian besar dengan garis ungu. Contohnya hanya petunjuk, bukan isi.
struct KolomTulis: View {
    let judul: LocalizedStringResource
    let contoh: LocalizedStringResource
    @Binding var teks: String
    var batas: Int
    var baris = 1...4
    var tinggi: CGFloat = 62

    var body: some View {
        TextField(
            String(localized: judul), text: $teks,
            prompt: Text(contoh).foregroundStyle(Color(.teksKedua)), axis: .vertical
        )
        .font(.body)
        .lineLimit(baris)
        .foregroundStyle(Color(.teksUtama))
        .padding(.horizontal, 22)
        .padding(.vertical, 18)
        .frame(minHeight: tinggi, alignment: .topLeading)
        .background(Color(.lembut), in: .rect(cornerRadius: Ukuran.radiusKartu))
        .overlay {
            RoundedRectangle(cornerRadius: Ukuran.radiusKartu)
                .strokeBorder(Color(.violet), lineWidth: 1.5)
        }
        .onChange(of: teks) { _, baru in
            if baru.count > batas { teks = String(baru.prefix(batas)) }
        }
        .accessibilityLabel(Text(judul))
    }
}
