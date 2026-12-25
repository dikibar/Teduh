import SwiftUI
import TeduhCore

/// Lukisan latar penuh layar dari Figma, beserta suasana yang bergerak di dalamnya.
enum Adegan: Hashable {
    case tempat(TempatBeranda, WaktuAdegan)
    case bukit(malam: Bool)
    case rak

    var gambar: ImageResource {
        switch self {
        case .tempat(.pohon, .pagi): .adeganPohonPagi
        case .tempat(.pohon, .siang): .adeganPohonSiang
        case .tempat(.pohon, .sore): .adeganPohonSore
        case .tempat(.pohon, .malam): .adeganPohonMalam
        case .tempat(.kolam, .pagi): .adeganKolamPagi
        case .tempat(.kolam, .siang), .tempat(.kolam, .sore): .adeganKolamSiang
        case .tempat(.kolam, .malam): .adeganKolamMalam
        case .tempat(.teras, .pagi): .adeganTerasPagi
        case .tempat(.teras, .siang), .tempat(.teras, .sore): .adeganTerasSiang
        case .tempat(.teras, .malam): .adeganTerasMalam
        case .tempat(.meja, .pagi): .adeganMejaPagi
        case .tempat(.meja, .siang), .tempat(.meja, .sore): .adeganMejaSiang
        case .tempat(.meja, .malam): .adeganMejaMalam
        case .bukit(malam: false): .adeganBukitTerang
        case .bukit(malam: true): .adeganBukitGelap
        case .rak: .adeganRak
        }
    }

    var suasana: [Suasana] {
        switch self {
        case .tempat(.pohon, .malam), .tempat(.kolam, .malam), .bukit(malam: true): [.kunang]
        case .tempat(.pohon, _): [.daun, .serbuk]
        case .tempat(.kolam, _): [.riak, .serbuk]
        case .tempat(.teras, .pagi), .tempat(.teras, .malam): [.hujan]
        case .tempat(.teras, _): [.daun]
        case .tempat(.meja, _): [.uap, .serbuk]
        case .bukit, .rak: [.serbuk]
        }
    }

    /// Bagian atasnya pucat, jadi sapaan dan bilah status memakai teks gelap.
    var atasTerang: Bool {
        switch self {
        case .tempat(.meja, let waktu): waktu != .malam
        case .rak: true
        case .tempat, .bukit: false
        }
    }
}

/// Adegan memenuhi layar. Isinya diletakkan dengan koordinat Figma 393 × 852 dan ikut membesar bersama gambarnya.
struct PanggungAdegan<Isi: View>: View {
    let adegan: Adegan
    @ViewBuilder let isi: Isi

    private static var ukuran: CGSize { CGSize(width: 393, height: 852) }

    var body: some View {
        GeometryReader { ruang in
            let skala = max(
                ruang.size.width / Self.ukuran.width, ruang.size.height / Self.ukuran.height)
            ZStack(alignment: .topLeading) {
                Image(adegan.gambar)
                    .resizable()
                    .frame(width: Self.ukuran.width, height: Self.ukuran.height)
                    .accessibilityHidden(true)
                ForEach(adegan.suasana, id: \.self) { GambarGerak(lukisan: $0.lukisan) }
                    .allowsHitTesting(false)
                isi
            }
            .frame(width: Self.ukuran.width, height: Self.ukuran.height, alignment: .topLeading)
            // Rata bawah, karena kartu di atasnya juga berpijak di dasar layar.
            .scaleEffect(skala, anchor: .bottom)
            .frame(width: ruang.size.width, height: ruang.size.height, alignment: .bottom)
            .clipped()
        }
        .ignoresSafeArea()
    }
}

/// Bayangan lembut di bawah karakter.
struct BayanganTokoh: View {
    let warna: Color
    let ukuran: CGSize
    let kabur: CGFloat

    var body: some View {
        Ellipse()
            .fill(warna)
            .frame(width: ukuran.width, height: ukuran.height)
            .blur(radius: kabur / 2)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Karakter kecil dengan namanya, bisa diketuk.
struct TokohBerlabel: View {
    let tokoh: Karakter
    let judul: LocalizedStringResource
    let lebar: CGFloat
    /// Jarak dari puncak karakter ke puncak labelnya.
    let turun: CGFloat
    let aksi: () -> Void

    var body: some View {
        Button(action: aksi) {
            VStack(spacing: 0) {
                TokohHidup(tokoh: tokoh, lebar: lebar).frame(height: turun, alignment: .top)
                LabelPanggung(judul: judul)
            }
        }
        .buttonStyle(.tekan)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(judul))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, aksi)
    }
}

struct LabelPanggung: View {
    let judul: LocalizedStringResource

    var body: some View {
        Text(judul)
            .font(.footnote.weight(.medium))
            .foregroundStyle(Color(.teksUtama))
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 10)
            .frame(height: 26)
            .background(Color(.latarTeduh), in: .rect(cornerRadius: 14))
            // Label ikut membesar bersama adegan, bukan bersama ukuran teks. Nama lengkapnya ada di tab Latihan.
            .dynamicTypeSize(...DynamicTypeSize.large)
    }
}
