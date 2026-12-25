import SwiftUI

extension EnvironmentValues {
    /// Tombol dan teks berada di atas kartu malam. Mengikuti adegan, bukan pengaturan perangkat.
    @Entry var diKartuMalam = false
}

/// Memudar sedikit saat ditekan. Dipakai kartu, karakter, dan tombol yang punya bentuk sendiri.
struct GayaTekan: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.6 : 1)
            .animation(.tekan, value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == GayaTekan {
    static var tekan: GayaTekan { GayaTekan() }
}

/// Pil tinta dan pil garis dari komponen "Button" di Figma.
struct GayaPil: ButtonStyle {
    enum Jenis {
        case tinta, garis, tenang
        /// Terang di atas adegan, siang maupun malam.
        case terang
        /// Meneruskan ke tempat lain, di samping tindakan utama.
        case lavender
        /// Menghapus, sesudah dan sebelum diyakinkan.
        case bahaya, hapus
    }

    let jenis: Jenis
    var tinggi: CGFloat = 56
    @Environment(\.isEnabled) private var aktif
    @Environment(\.diKartuMalam) private var malam

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .multilineTextAlignment(.center)
            .foregroundStyle(warnaTeks)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: jenis == .tenang || jenis == .hapus ? 44 : tinggi)
            .background {
                RoundedRectangle(cornerRadius: Ukuran.radiusBesar)
                    .fill(warnaLatar)
            }
            .overlay {
                if jenis == .garis {
                    RoundedRectangle(cornerRadius: Ukuran.radiusBesar)
                        .strokeBorder(malam ? Color(.garisMalam) : Color(.garisTombol))
                }
            }
            .contentShape(.rect(cornerRadius: Ukuran.radiusBesar))
            .opacity(aktif ? (configuration.isPressed ? 0.6 : 1) : 0.4)
            .animation(.tekan, value: configuration.isPressed)
            .animation(.pilih, value: aktif)
    }

    private var warnaLatar: Color {
        switch jenis {
        case .tinta: malam ? Color(.latarTeduh) : Color(.tinta)
        case .terang: Color(.latarTeduh)
        case .lavender: Color(.lavender)
        case .bahaya: Color(.mawar)
        case .garis, .tenang, .hapus: .clear
        }
    }

    private var warnaTeks: Color {
        switch jenis {
        case .terang: Color(.teksUtama)
        case .lavender: Color(.diAtasLavender)
        case .bahaya, .hapus: Color(.diAtasMawar)
        case .tinta: malam ? Color(.teksUtama) : Color(.diAtasTinta)
        case .garis: malam ? Color(.diAtasTinta) : Color(.teksUtama)
        case .tenang: malam ? Color(.teksMalam) : Color(.teksKedua)
        }
    }
}

extension ButtonStyle where Self == GayaPil {
    static var pilTinta: GayaPil { GayaPil(jenis: .tinta) }
    static var pilGaris: GayaPil { GayaPil(jenis: .garis) }
    static var pilTenang: GayaPil { GayaPil(jenis: .tenang) }
    static var pilTerang: GayaPil { GayaPil(jenis: .terang) }
    static var pilLavender: GayaPil { GayaPil(jenis: .lavender) }
    static var pilBahaya: GayaPil { GayaPil(jenis: .bahaya) }
    static var pilHapus: GayaPil { GayaPil(jenis: .hapus) }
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

/// Dua pil berdampingan, atau bertumpuk bila teksnya tidak muat.
struct PasanganPil<Isi: View>: View {
    var jarak: CGFloat = 8
    @ViewBuilder let isi: Isi

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: jarak) { isi }.lineLimit(1)
            VStack(spacing: jarak) { isi }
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
        .buttonStyle(.tekan)
        .accessibilityLabel(judul)
    }
}
