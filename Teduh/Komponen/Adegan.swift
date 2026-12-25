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
        case .bukit(let malam): !malam
        case .tempat: false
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
                if adegan == .rak { JarumJam().offset(x: 288, y: 192) }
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

/// Jam dinding di atas rak menunjukkan waktu sekarang, menutupi jarum yang ada di gambarnya.
private struct JarumJam: View {
    var body: some View {
        TimelineView(.everyMinute) { konteks in
            let bagian = Calendar.teduh.dateComponents([.hour, .minute], from: konteks.date)
            let menit = Double(bagian.minute ?? 0)
            let jam = Double((bagian.hour ?? 0) % 12) + menit / 60
            ZStack {
                Circle().fill(Color(.mukaJam)).frame(width: 40, height: 40)
                jarum(panjang: 12.5, tebal: 4, sudut: jam * 30)
                jarum(panjang: 17, tebal: 3.5, sudut: menit * 6)
                Circle().fill(Color(.titikJam)).frame(width: 6, height: 6)
            }
            .frame(width: 60, height: 60)
        }
        .accessibilityHidden(true)
    }

    private func jarum(panjang: CGFloat, tebal: CGFloat, sudut: Double) -> some View {
        Capsule()
            .fill(Color(.jarumJam))
            .frame(width: tebal, height: panjang + tebal)
            .offset(y: -panjang / 2)
            .rotationEffect(.degrees(sudut))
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
        .accessibilityLabel(Text(judul))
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
