import SwiftUI

/// Layar di atas adegan penuh: kepala, sapaan di tengah, lalu pilihan di dasar.
/// Pada teks sangat besar, semuanya pindah ke gulungan tanpa gambar.
struct LayarAdegan<Panggung: View, Kanan: View, Bawah: View>: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    @Environment(\.diKartuMalam) private var malam
    var kepala: LocalizedStringResource?
    var silang = true
    var judul: Text?
    var keterangan: Text?
    let tutup: () -> Void
    @ViewBuilder let panggung: Panggung
    @ViewBuilder let kanan: Kanan
    @ViewBuilder let bawah: Bawah

    var body: some View {
        if ukuranTeks.isAccessibilitySize {
            VStack(spacing: 0) {
                barisKepala
                ScrollView {
                    VStack(spacing: 20) {
                        sapaan
                        dasar
                    }
                    .padding(.top, 12)
                }
            }
            .environment(\.diKartuMalam, false)
            .background(Color(.latarTeduh).ignoresSafeArea())
        } else {
            VStack(spacing: 0) {
                barisKepala
                sapaan.padding(.top, 6)
                Spacer(minLength: 0)
                dasar
            }
            .background { panggung }
        }
    }

    private var barisKepala: some View {
        HStack {
            TombolBulat(
                judul: silang ? "Tutup" : "Kembali", gambar: Image(silang ? .ikonX : .ikonArrowLeft),
                aksi: tutup)
            Text(kepala ?? "")
                .font(.title3.bold())
                .foregroundStyle(Color(.teksUtama))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
                .accessibilityHidden(kepala == nil)
            ZStack { kanan }.frame(width: 52, height: 52)
        }
        .padding(.horizontal, 20)
    }

    private var sapaan: some View {
        let gelap = malam && !ukuranTeks.isAccessibilitySize
        return VStack(spacing: 8) {
            judul?
                .font(.title.bold())
                .foregroundStyle(gelap ? .white : Color(.teksUtama))
                .accessibilityAddTraits(.isHeader)
            keterangan?
                .font(.body)
                .foregroundStyle(gelap ? .white : Color(.teksUtama).opacity(0.8))
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: 300)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
    }

    private var dasar: some View {
        VStack(spacing: 12) { bawah }
            .padding(.horizontal, 20)
            .padding(.bottom, 4)
    }
}

extension LayarAdegan where Kanan == EmptyView {
    init(
        kepala: LocalizedStringResource? = nil, silang: Bool = true, judul: Text? = nil,
        keterangan: Text? = nil, tutup: @escaping () -> Void, @ViewBuilder panggung: () -> Panggung,
        @ViewBuilder bawah: () -> Bawah
    ) {
        self.init(
            kepala: kepala, silang: silang, judul: judul, keterangan: keterangan, tutup: tutup,
            panggung: panggung, kanan: { EmptyView() }, bawah: bawah)
    }
}

/// Kartu putih di dasar adegan rak: judul, keterangan, isi, lalu tombol.
struct KartuAdegan<Isi: View>: View {
    var judul: Text?
    var keterangan: Text?
    @ViewBuilder let isi: Isi

    var body: some View {
        VStack(spacing: 12) {
            if let judul {
                VStack(alignment: .leading, spacing: 4) {
                    judul
                        .font(.title3.bold())
                        .foregroundStyle(Color(.teksUtama))
                        .accessibilityAddTraits(.isHeader)
                    keterangan?.font(.body).foregroundStyle(Color(.teksKedua))
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
            }
            isi
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 20)
        .background(Color(.latarTeduh), in: .rect(cornerRadius: Ukuran.radiusBesar))
    }
}

/// Layar melaporkan bahwa bagian atasnya gelap, supaya `LayarUtama` memutihkan bilah status.
struct AtasGelap: PreferenceKey {
    static let defaultValue = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) { value = value || nextValue() }
}
