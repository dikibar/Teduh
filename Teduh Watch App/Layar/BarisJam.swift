import SwiftUI

/// Satu baris daftar di Watch: gambar kecil, judul, dan keterangan bila ada.
struct BarisJam<Gambar: View>: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let judul: Text
    var keterangan: Text?
    @ViewBuilder let gambar: Gambar

    var body: some View {
        HStack(spacing: 8) {
            if !ukuranTeks.isAccessibilitySize {
                gambar.frame(minWidth: 36, minHeight: 36).accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 0) {
                judul.font(.body.weight(.semibold)).foregroundStyle(Color(.krem))
                keterangan?.font(.footnote).foregroundStyle(Color(.teksLembut))
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.leading, 8)
        .padding(.trailing, 6)
        .padding(.vertical, 6)
        .frame(minHeight: 52)
        .background(Color(.timbul), in: .rect(cornerRadius: 18))
        .contentShape(.rect(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }
}

/// Ikon atau huruf di dalam lingkaran berwarna.
struct LencanaJam<Isi: View>: View {
    enum Warna {
        case lavender, aprikot, mint, mawar

        fileprivate var latar: Color {
            switch self {
            case .lavender: Color(.lavender)
            case .aprikot: Color(.avatarAprikot)
            case .mint: Color(.avatarMint)
            case .mawar: Color(.mawar)
            }
        }

        fileprivate var depan: Color {
            switch self {
            case .lavender: Color(.diAtasLavender)
            case .aprikot: Color(.diAtasAprikot)
            case .mint: Color(.diAtasMint)
            case .mawar: Color(.diAtasMawar)
            }
        }
    }

    let warna: Warna
    @ViewBuilder let isi: Isi

    var body: some View {
        isi.foregroundStyle(warna.depan).frame(width: 36, height: 36).background(warna.latar, in: .circle)
    }
}

struct IkonLencana: View {
    let gambar: ImageResource

    var body: some View { Image(gambar).resizable().frame(width: 20, height: 20) }
}
