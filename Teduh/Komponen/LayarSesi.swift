import SwiftUI

enum Latar {
    case polos
    /// Untuk sesi napas.
    case awan
    /// Untuk bekal.
    case toska
}

/// Rangka layar sesi: kepala tetap, isi bisa digulir pada teks besar, dan tombol selalu terjangkau.
struct LayarSesi<Kanan: View, Isi: View, Bawah: View>: View {
    var judul: LocalizedStringResource?
    /// Tanda silang untuk menutup, bukan panah kembali.
    var silang = false
    var warna: Color?
    var tinggiWarna: CGFloat = 560
    var latar = Latar.polos
    /// Pada teks sangat besar, bagian bawah ikut tergulir. Dipakai bila isinya harus terbaca sebelum memilih.
    var bawahTergulir = false
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    @State private var terpotong = false
    let tutup: () -> Void
    @ViewBuilder let kanan: Kanan
    @ViewBuilder let isi: Isi
    @ViewBuilder let bawah: Bawah

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TombolBulat(
                    judul: silang ? "Tutup" : "Kembali", gambar: Image(silang ? .ikonX : .ikonArrowLeft),
                    aksi: tutup)
                Text(judul ?? "")
                    .font(.title3.bold())
                    .foregroundStyle(Color(.teksUtama))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityHidden(judul == nil)
                ZStack { kanan }.frame(width: 52, height: 52)
            }
            .padding(.horizontal, 20)
            GeometryReader { ruang in
                ScrollView {
                    VStack(spacing: 0) {
                        isi
                        if menyatu { bagianBawah }
                    }
                    .frame(maxWidth: .infinity, minHeight: ruang.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
                // Riak karakter boleh melewati tepi, tetapi teks yang digulir tidak boleh menembus kepala.
                .scrollClipDisabled(!terpotong)
                .onScrollGeometryChange(for: Bool.self) { letak in
                    let panjang = letak.contentSize.height > letak.containerSize.height + 1
                    return letak.contentOffset.y + letak.contentInsets.top > 1 || (latar != .polos && panjang)
                } action: { _, baru in
                    terpotong = baru
                }
            }
            .zIndex(-1)
            if !menyatu {
                // Isi yang panjang tergulir di balik tombol, bukan menembusnya.
                bagianBawah.background { if latar == .polos { Color(.latarTeduh).ignoresSafeArea() } }
            }
        }
        .background(alignment: .top) {
            if let warna {
                LinearGradient(colors: [warna, warna.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: tinggiWarna)
                    .ignoresSafeArea()
            }
        }
        .background {
            switch latar {
            case .polos: Color(.latarTeduh).ignoresSafeArea()
            case .awan: LatarAwan()
            case .toska: LatarToska()
            }
        }
    }

    private var menyatu: Bool { bawahTergulir && ukuranTeks.isAccessibilitySize }

    private var bagianBawah: some View {
        VStack(spacing: 10) { bawah }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 8)
    }
}

/// Karakter di dalam riak lingkaran. Riaknya tidak ikut memakan ruang.
struct PanggungTokoh: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let tokoh: Karakter
    var cara = GambarGerak.Cara.hidup
    var lebar: CGFloat = 200
    /// Dua lingkaran samar, untuk layar yang bertanya, bukan sesi.
    var ringkas = false

    var body: some View {
        // Pada teks sangat besar, arahan lebih penting daripada gambar.
        if !ukuranTeks.isAccessibilitySize {
            TokohHidup(tokoh: tokoh, cara: cara, lebar: lebar)
                .frame(height: ringkas ? 200 : 220)
                .background {
                    ZStack {
                        if ringkas {
                            LingkaranSamar()
                        } else {
                            lingkaran(220, isi: 0.24, garis: 0.6, tebal: 2)
                            lingkaran(300, garis: 0.7, tebal: 1.5)
                            lingkaran(384, garis: 0.5, tebal: 1.5)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
        }
    }

    private func lingkaran(_ garisTengah: CGFloat, isi: Double = 0, garis: Double = 0, tebal: CGFloat = 0)
        -> some View
    {
        Circle()
            .fill(.white.opacity(isi))
            .strokeBorder(.white.opacity(garis), lineWidth: tebal)
            .frame(width: garisTengah, height: garisTengah)
    }
}

/// Dua lingkaran samar di belakang karakter atau kertas.
struct LingkaranSamar: View {
    var body: some View {
        ZStack {
            Circle().fill(.white.opacity(0.3)).frame(width: 300, height: 300)
            Circle().fill(.white.opacity(0.4)).frame(width: 216, height: 216)
        }
        .accessibilityHidden(true)
    }
}
