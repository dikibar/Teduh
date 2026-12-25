import SwiftUI

/// Pil tinta dan pil garis dari komponen "Button" di Figma.
struct GayaPil: ButtonStyle {
    enum Jenis {
        case tinta, garis
    }

    let jenis: Jenis

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.callout.weight(.medium))
            .multilineTextAlignment(.center)
            .foregroundStyle(jenis == .tinta ? Color(.diAtasTinta) : Color(.teksUtama))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background {
                RoundedRectangle(cornerRadius: 28)
                    .fill(jenis == .tinta ? Color(.tinta) : .clear)
            }
            .overlay {
                if jenis == .garis {
                    RoundedRectangle(cornerRadius: 28).strokeBorder(Color(.garisTombol))
                }
            }
            .contentShape(.rect(cornerRadius: 28))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension ButtonStyle where Self == GayaPil {
    static var pilTinta: GayaPil { GayaPil(jenis: .tinta) }
    static var pilGaris: GayaPil { GayaPil(jenis: .garis) }
}

/// Tombol bulat 52 pt di sudut layar sesi.
struct TombolBulat: View {
    let judul: LocalizedStringKey
    let gambar: Image
    let aksi: () -> Void

    var body: some View {
        Button(action: aksi) {
            gambar
                .font(.title3)
                .dynamicTypeSize(...DynamicTypeSize.large)
                .foregroundStyle(Color(.teksUtama))
                .frame(width: 52, height: 52)
                .background(Color(.lembut), in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(judul)
    }
}
