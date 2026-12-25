import SwiftUI

/// Pil tinta dan pil garis dari komponen "Button" di Figma.
struct GayaPil: ButtonStyle {
    enum Jenis {
        case tinta, garis, tenang
    }

    let jenis: Jenis
    @Environment(\.isEnabled) private var aktif

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.callout.weight(.medium))
            .multilineTextAlignment(.center)
            .foregroundStyle(warnaTeks)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: jenis == .tenang ? 44 : 56)
            .background {
                RoundedRectangle(cornerRadius: Ukuran.radiusBesar)
                    .fill(jenis == .tinta ? Color(.tinta) : .clear)
            }
            .overlay {
                if jenis == .garis {
                    RoundedRectangle(cornerRadius: Ukuran.radiusBesar).strokeBorder(Color(.garisTombol))
                }
            }
            .contentShape(.rect(cornerRadius: Ukuran.radiusBesar))
            .opacity(aktif ? (configuration.isPressed ? 0.7 : 1) : 0.4)
    }

    private var warnaTeks: Color {
        switch jenis {
        case .tinta: Color(.diAtasTinta)
        case .garis: Color(.teksUtama)
        case .tenang: Color(.teksKedua)
        }
    }
}

extension ButtonStyle where Self == GayaPil {
    static var pilTinta: GayaPil { GayaPil(jenis: .tinta) }
    static var pilGaris: GayaPil { GayaPil(jenis: .garis) }
    static var pilTenang: GayaPil { GayaPil(jenis: .tenang) }
}

/// Ikon 20 pt di dalam pil.
struct LabelPil: View {
    let judul: LocalizedStringResource
    let gambar: ImageResource

    var body: some View {
        HStack(spacing: 10) {
            Image(gambar).resizable().frame(width: 20, height: 20).accessibilityHidden(true)
            Text(judul)
        }
    }
}

/// Tombol bulat 52 pt di sudut layar.
struct TombolBulat: View {
    let judul: LocalizedStringKey
    let gambar: Image
    let aksi: () -> Void

    var body: some View {
        Button(action: aksi) {
            gambar
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .foregroundStyle(Color(.teksUtama))
                .frame(width: 52, height: 52)
                .background(Color(.lembut), in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(judul)
    }
}
