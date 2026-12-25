import SwiftUI

extension View {
    /// Kartu persik pucat dengan garis tepi tipis, dari komponen "Cards" di Figma.
    func kartu(
        radius: CGFloat = Ukuran.radiusBaris, warna: Color = Color(.kartuTeduh),
        garis: Color = Color(.garisKartu)
    ) -> some View {
        background(warna, in: .rect(cornerRadius: radius))
            .overlay {
                RoundedRectangle(cornerRadius: radius).strokeBorder(garis)
            }
    }

    func latarTeduh() -> some View {
        scrollContentBackground(.hidden).background(Color(.latarTeduh))
    }
}

/// Latar awan dari Figma, untuk sesi napas.
struct LatarAwan: View {
    var body: some View {
        Image(.latarAwan)
            .resizable()
            .background(Color(.latarTeduh))
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

/// Latar bekal: toska yang memudar, dua lingkaran samar, dan gelombang putih di dasar.
struct LatarToska: View {
    var body: some View {
        GeometryReader { ruang in
            ZStack(alignment: .top) {
                LinearGradient(
                    stops: [
                        .init(color: Color(.toskaAtas), location: 0),
                        .init(color: Color(.toskaTengah), location: 0.55),
                        .init(color: Color(.toskaBawah), location: 1),
                    ], startPoint: .top, endPoint: .bottom)
                Circle().fill(.white.opacity(0.35)).frame(width: 460, height: 460).offset(y: 190)
                Circle().fill(.white.opacity(0.4)).frame(width: 320, height: 320).offset(y: 260)
                Gelombang()
                    .fill(.white.opacity(0.45))
                    .frame(height: ruang.size.height * 0.275)
                    .frame(maxHeight: .infinity, alignment: .bottom)
            }
            .frame(width: ruang.size.width, height: ruang.size.height, alignment: .top)
            .clipped()
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private nonisolated struct Gelombang: Shape {
        func path(in kotak: CGRect) -> Path {
            Path { jalur in
                jalur.move(to: CGPoint(x: 0, y: 22))
                jalur.addCurve(
                    to: CGPoint(x: kotak.width, y: 8),
                    control1: CGPoint(x: kotak.width * 0.35, y: -20),
                    control2: CGPoint(x: kotak.width * 0.65, y: 40))
                jalur.addLine(to: CGPoint(x: kotak.width, y: kotak.height))
                jalur.addLine(to: CGPoint(x: 0, y: kotak.height))
                jalur.closeSubpath()
            }
        }
    }
}

struct Lencana: View {
    enum Gaya {
        case lavender, aprikot, mint, mawar, mentega, lembut, toska
        /// Di atas kartu mawar.
        case mawarTerang

        var warnaLatar: Color {
            switch self {
            case .lavender: Color(.lavender)
            case .aprikot: Color(.aprikot)
            case .mint: Color(.mintLembut)
            case .mawar: Color(.mawar)
            case .mentega: Color(.mentega)
            case .lembut: Color(.lembut)
            case .toska: Color(.toska)
            case .mawarTerang: Color(.latarTeduh)
            }
        }

        var warnaDepan: Color {
            switch self {
            case .lavender: Color(.diAtasLavender)
            case .aprikot: Color(.diAtasAprikot)
            case .mint: Color(.diAtasMint)
            case .mawar, .mawarTerang: Color(.diAtasMawar)
            case .mentega: Color(.diAtasMentega)
            case .lembut: Color(.teksKedua)
            case .toska: Color(.diAtasToska)
            }
        }
    }

    let gambar: Image
    let gaya: Gaya

    var body: some View {
        gambar
            .resizable()
            .scaledToFit()
            .frame(width: 22, height: 22)
            .foregroundStyle(gaya.warnaDepan)
            .frame(width: 42, height: 42)
            .background(gaya.warnaLatar, in: .circle)
            .accessibilityHidden(true)
    }
}

/// Judul layar utama. Bilah navigasi disembunyikan, jadi judul ditandai sebagai heading.
struct JudulLayar: View {
    let judul: LocalizedStringResource
    let keterangan: Text

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(judul)
                .gayaJudul()
            keterangan
                .gayaKeterangan()
        }
    }
}

struct JudulBagian: View {
    let judul: LocalizedStringKey

    var body: some View {
        Text(judul)
            .font(.title3.bold())
            .foregroundStyle(Color(.teksUtama))
            .accessibilityAddTraits(.isHeader)
            .padding(.leading, 8)
    }
}

/// Keterangan singkat dengan ikon kecil di kiri.
struct BarisInfo: View {
    let gambar: ImageResource
    let teks: Text

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(gambar)
                .resizable()
                .frame(width: 20, height: 20)
                .foregroundStyle(Color(.diAtasLavender))
                .accessibilityHidden(true)
            teks
                .gayaKeterangan()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}
