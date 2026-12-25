import SwiftUI

/// "Choice row" di Figma.
struct BarisPilihan: View {
    let judul: LocalizedStringResource
    var keterangan: LocalizedStringResource?
    let terpilih: Bool
    let aksi: () -> Void

    var body: some View {
        Button(action: aksi) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(judul)
                        .font(.callout.weight(.medium))
                        .foregroundStyle(Color(.teksUtama))
                    if let keterangan {
                        Text(keterangan)
                            .font(.subheadline)
                            .foregroundStyle(terpilih ? Color(.diAtasLavender) : Color(.teksKedua))
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                TandaPilih(terpilih: terpilih)
            }
            .padding(.leading, 20)
            .padding(.trailing, 16)
            .padding(.vertical, 12)
            .frame(minHeight: 62)
            .permukaanPilihan(
                terpilih: terpilih, dasar: Color(.kartuTeduh), garis: Color(.garisKartu),
                radius: Ukuran.radiusBaris)
        }
        .buttonStyle(.tekan)
        .accessibilityAddTraits(terpilih ? .isSelected : [])
    }
}

struct TandaPilih: View {
    let terpilih: Bool
    var ukuran: CGFloat = 26

    var body: some View {
        ZStack {
            if terpilih {
                Circle().fill(Color(.tinta))
                Image(.ikonCheck)
                    .resizable()
                    .frame(width: ukuran * 0.58, height: ukuran * 0.58)
                    .foregroundStyle(Color(.diAtasTinta))
            } else {
                Circle().strokeBorder(Color(.garisPutus), lineWidth: 1.5)
            }
        }
        .frame(width: ukuran, height: ukuran)
        .accessibilityHidden(true)
    }
}

/// "Chip" di Figma.
struct Kepingan: View {
    let judul: LocalizedStringResource
    let terpilih: Bool
    let aksi: () -> Void

    var body: some View {
        Button(action: aksi) {
            HStack(spacing: 8) {
                if terpilih {
                    Image(.ikonCheck).resizable().frame(width: 16, height: 16).accessibilityHidden(true)
                }
                Text(judul).font(.subheadline.weight(.medium)).multilineTextAlignment(.leading)
            }
            .foregroundStyle(terpilih ? Color(.diAtasLavender) : Color(.teksUtama))
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .frame(minHeight: 46)
            .permukaanPilihan(
                terpilih: terpilih, dasar: Color(.lembut), garis: Color(.garisGrafik), radius: 23)
        }
        .buttonStyle(.tekan)
        .accessibilityAddTraits(terpilih ? .isSelected : [])
    }
}

extension View {
    func permukaanPilihan(terpilih: Bool, dasar: Color, garis: Color, radius: CGFloat) -> some View {
        background(terpilih ? Color(.lavender) : dasar, in: .rect(cornerRadius: radius))
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(terpilih ? Color(.violet) : garis, lineWidth: terpilih ? 1.5 : 1)
            }
            .contentShape(.rect(cornerRadius: radius))
            .animation(.pilih, value: terpilih)
    }
}

/// Menyusun kepingan ke baris berikutnya bila tidak muat.
struct SusunanAlir: Layout {
    var jarak: CGFloat = 8
    var jarakBaris: CGFloat = 10

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let letak = susun(subviews, lebar: proposal.width ?? .infinity)
        return CGSize(width: proposal.width ?? letak.lebar, height: letak.tinggi)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (bagian, kotak) in zip(subviews, susun(subviews, lebar: bounds.width).kotak) {
            bagian.place(
                at: CGPoint(x: bounds.minX + kotak.minX, y: bounds.minY + kotak.minY),
                proposal: ProposedViewSize(kotak.size))
        }
    }

    private func susun(_ bagian: Subviews, lebar: CGFloat) -> (
        kotak: [CGRect], lebar: CGFloat, tinggi: CGFloat
    ) {
        var kotak: [CGRect] = []
        var x = 0.0
        var y = 0.0
        var tinggiBaris = 0.0
        var terlebar = 0.0
        for satu in bagian {
            let ukuran = satu.sizeThatFits(ProposedViewSize(width: lebar, height: nil))
            if x > 0, x + ukuran.width > lebar {
                x = 0
                y += tinggiBaris + jarakBaris
                tinggiBaris = 0
            }
            kotak.append(CGRect(origin: CGPoint(x: x, y: y), size: ukuran))
            x += ukuran.width + jarak
            terlebar = max(terlebar, x - jarak)
            tinggiBaris = max(tinggiBaris, ukuran.height)
        }
        return (kotak, terlebar, y + tinggiBaris)
    }
}

struct BilahKemajuan: View {
    let selesai: Int
    let jumlah: Int
    var sisa = Color(.lavender)

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<jumlah, id: \.self) { nomor in
                Capsule().fill(nomor < selesai ? Color(.violet) : sisa).frame(height: 6)
            }
        }
        .accessibilityHidden(true)
    }
}
