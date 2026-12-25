import SwiftUI

struct BarisSakelar: View {
    let gambar: ImageResource
    let judul: LocalizedStringKey
    let keterangan: Text
    var gaya = Lencana.Gaya.lavender
    @Binding var menyala: Bool

    var body: some View {
        IsiSakelar(gambar: gambar, gaya: gaya, judul: judul, keterangan: keterangan, menyala: $menyala)
            .padding(.leading, 14)
            .padding(.trailing, 16)
            .padding(.vertical, 12)
            .kartu()
    }
}

/// Lencana, judul, dan sakelar tanpa kartunya.
struct IsiSakelar: View {
    let gambar: ImageResource
    var gaya = Lencana.Gaya.lavender
    let judul: LocalizedStringKey
    let keterangan: Text
    @Binding var menyala: Bool
    /// Bila ada, teksnya membuka penjelasan dan hanya sakelarnya yang mengubah pilihan.
    var buka: (() -> Void)?

    var body: some View {
        Group {
            if let buka {
                HStack(spacing: 14) {
                    Button(action: buka) { label.contentShape(.rect) }.buttonStyle(.tekan)
                    Toggle(judul, isOn: $menyala).labelsHidden()
                }
            } else {
                Toggle(isOn: $menyala) { label }
            }
        }
        .tint(Color(.sakelar))
    }

    private var label: some View {
        HStack(spacing: 14) {
            Lencana(gambar: Image(gambar), gaya: gaya)
            VStack(alignment: .leading, spacing: 2) {
                Text(judul)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color(.teksUtama))
                keterangan
                    .gayaKeterangan()
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
