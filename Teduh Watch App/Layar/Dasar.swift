import SwiftUI
import TeduhAplikasi

/// Isi di tengah dan tombol di dasar. Bisa digulir bila teks membesar.
struct LayarJam<Isi: View, Bawah: View>: View {
    let judul: LocalizedStringResource
    var bisaKembali = true
    @ViewBuilder let isi: Isi
    @ViewBuilder let bawah: Bawah

    var body: some View {
        GeometryReader { ruang in
            ScrollView {
                VStack(spacing: 6) {
                    Spacer(minLength: 0)
                    isi
                    Spacer(minLength: 0)
                    bawah
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: ruang.size.height + 8)
                .padding(.top, -8)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .judulJam(judul, bisaKembali: bisaKembali)
    }
}

extension View {
    /// Judul sebaris dengan jam seperti di Figma, supaya tombol di dasar tidak terdesak keluar layar.
    func judulJam(_ judul: LocalizedStringResource, bisaKembali: Bool = true) -> some View {
        modifier(JudulJam(judul: judul, bisaKembali: bisaKembali))
    }
}

private struct JudulJam: ViewModifier {
    @Environment(\.dismiss) private var tutup
    let judul: LocalizedStringResource
    let bisaKembali: Bool

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Group {
                        if bisaKembali {
                            Button {
                                tutup()
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "chevron.left").fontWeight(.semibold)
                                    Text(judul).foregroundStyle(Color(.lila))
                                }
                                .frame(minHeight: 32)
                                .contentShape(.rect)
                            }
                            .accessibilityLabel("Kembali")
                            .accessibilityValue(Text(judul))
                        } else {
                            Text(judul).foregroundStyle(Color(.lila)).accessibilityAddTraits(.isHeader)
                        }
                    }
                    .buttonStyle(.plain)
                    .font(.footnote.weight(.medium))
                    .fixedSize()
                }
            }
    }
}

struct GayaPilJam: ButtonStyle {
    enum Jenis { case krem, lavender, gelap }
    let jenis: Jenis

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(warnaTeks)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, minHeight: 42)
            .background(latar, in: .rect(cornerRadius: 22))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }

    private var latar: Color {
        switch jenis {
        case .krem: Color(.krem)
        case .lavender: Color(.lavender)
        case .gelap: Color(.timbul)
        }
    }

    private var warnaTeks: Color {
        switch jenis {
        case .krem: Color(.tintaJam)
        case .lavender: Color(.diAtasLavender)
        case .gelap: Color(.krem)
        }
    }
}

extension ButtonStyle where Self == GayaPilJam {
    static var krem: GayaPilJam { GayaPilJam(jenis: .krem) }
    static var lavender: GayaPilJam { GayaPilJam(jenis: .lavender) }
    static var gelap: GayaPilJam { GayaPilJam(jenis: .gelap) }
}

struct LabelIkon: View {
    let judul: LocalizedStringKey
    let gambar: ImageResource

    var body: some View {
        HStack(spacing: 6) {
            Image(gambar).resizable().frame(width: 16, height: 16).accessibilityHidden(true)
            Text(judul)
        }
    }
}

struct Tokoh: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let gambar: ImageResource
    let tinggi: CGFloat

    var body: some View {
        if !ukuranTeks.isAccessibilitySize {
            Image(gambar).resizable().scaledToFit().frame(height: tinggi).accessibilityHidden(true)
        }
    }
}
