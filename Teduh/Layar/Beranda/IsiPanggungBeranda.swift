import SwiftUI
import TeduhCore

/// Karakter di dalam adegan Beranda, dengan koordinat Figma 393 × 852.
struct IsiPanggungBeranda: View {
    let keadaan: KeadaanBeranda
    let buka: (TujuanBeranda) -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            if keadaan.pakaiLuring {
                KarakterLuring(buka: latih)
            } else {
                switch keadaan.isi {
                case .tempat(let tempat): PenghuniTempat(tempat: tempat, malam: keadaan.malam, buka: buka)
                case .pertanyaan: PilihanSementara(buka: latih)
                case .bukaTitipan:
                    BayanganTokoh(
                        warna: Color(.diAtasAprikot), ukuran: CGSize(width: 160, height: 10), kabur: 4
                    )
                    .offset(x: 76, y: 438)
                    TokohUtama(tokoh: .titip, judul: "Buka titipan", lebar: 240) { buka(.bukaTitipan) }
                        .offset(x: 36, y: 244)
                case .bekal(let satu):
                    bayangan(x: 72, y: 431)
                    TokohUtama(tokoh: .bekal, judul: "Pakai bekal", lebar: 222) { buka(.bekal(satu)) }
                        .offset(x: 40, y: 246.5)
                    PesanTergantung(x: 313, y: 198, tali: 54) { latih(.pesanDiri) }
                    TokohBerlabel(tokoh: .getaran, judul: "Ke kolam", lebar: 80, turun: 75.3) {
                        buka(.singgah(.kolam))
                    }
                    .frame(width: 80).offset(x: 288, y: 344)
                case .titipLagi:
                    bayangan(x: 74, y: 438)
                    TokohUtama(tokoh: .titip, judul: "Titip khawatir", lebar: 222) { buka(.titipKhawatir) }
                        .offset(x: 42, y: 252.5)
                    PesanTergantung(x: 313, y: 198, tali: 54) { latih(.pesanDiri) }
                    TokohBerlabel(tokoh: .getaran, judul: "Ke kolam", lebar: 80, turun: 75.3) {
                        buka(.singgah(.kolam))
                    }
                    .frame(width: 80).offset(x: 288, y: 346)
                }
            }
        }
    }

    private func latih(_ aktivitas: Aktivitas) { buka(.latihan(aktivitas)) }

    private func bayangan(x: CGFloat, y: CGFloat) -> some View {
        BayanganTokoh(
            warna: Color(.bayangRumput).opacity(keadaan.malam ? 0.6 : 0.4),
            ukuran: CGSize(width: 158, height: 18), kabur: 8
        )
        .offset(x: x, y: y)
    }
}

private struct PenghuniTempat: View {
    let tempat: TempatBeranda
    let malam: Bool
    let buka: (TujuanBeranda) -> Void

    var body: some View {
        if tempat == .pohon {
            BayanganTokoh(
                warna: Color(.bayangRumput).opacity(malam ? 0.6 : 0.4),
                ukuran: CGSize(width: 158, height: 18), kabur: 8
            )
            .offset(x: 71, y: 466)
        }
        TokohUtama(tokoh: tempat.aktivitas.karakter, judul: tempat.aktivitas.nama, lebar: 224) {
            buka(tempat == .meja ? .menulis : .latihan(tempat.aktivitas))
        }
        .offset(x: 38, y: tinggiTokoh)
        switch tempat {
        case .pohon: PesanTergantung(x: 313, y: 206, tali: 54, aksi: pesan)
        case .kolam: PesanTergantung(x: 271, y: 208, tali: 34, aksi: pesan)
        case .teras: PesanTergantung(x: 289, y: 202, tali: 40, aksi: pesan)
        case .meja:
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(.violet))
                .frame(width: 92, height: 8)
                .offset(x: 286, y: 239.3)
                .accessibilityHidden(true)
        }
        TokohBerlabel(
            tokoh: tetangga.aktivitas.karakter, judul: tetangga.ajakanPindah, lebar: 80,
            turun: tempat == .meja ? 89.3 : 75.3
        ) { buka(.singgah(tetangga)) }
        .frame(width: 80)
        .offset(x: tempat == .meja ? 292 : 288, y: tempat == .meja ? 166 : 384)
    }

    private var tetangga: TempatBeranda { tempat.tetangga }
    private func pesan() { buka(.latihan(.pesanDiri)) }

    private var tinggiTokoh: CGFloat {
        switch tempat {
        case .pohon: 292.7
        case .kolam: 309.7
        case .teras: 307.7
        case .meja: 302.7
        }
    }
}

/// Karakter besar yang bisa diketuk untuk langsung mulai.
private struct TokohUtama: View {
    let tokoh: Karakter
    let judul: LocalizedStringResource
    let lebar: CGFloat
    let aksi: () -> Void

    var body: some View {
        Button(action: aksi) { TokohHidup(tokoh: tokoh, lebar: lebar).contentShape(.rect) }
            .buttonStyle(.tekan)
            .accessibilityLabel(Text(judul))
    }
}

/// Amplop yang digantung pada tali. `x` dan `y` adalah ujung atas talinya.
private struct PesanTergantung: View {
    let x: CGFloat
    let y: CGFloat
    let tali: CGFloat
    let aksi: () -> Void

    var body: some View {
        Rectangle()
            .fill(.white.opacity(0.9))
            .frame(width: 2, height: tali)
            .offset(x: x, y: y)
            .accessibilityHidden(true)
        TokohBerlabel(
            tokoh: .pesan, judul: Aktivitas.pesanDiri.nama, lebar: 76, turun: 61.7, aksi: aksi
        )
        .frame(width: 111)
        .offset(x: x - 54.5, y: y + tali - 8)
    }
}

/// Sebelum pertanyaannya selesai, empat latihan boleh dipilih sendiri.
private struct PilihanSementara: View {
    let buka: (Aktivitas) -> Void

    private let letak: [(aktivitas: Aktivitas, x: CGFloat, y: CGFloat)] = [
        (.amatiSekitar, 0, 322), (.suaraTenang, 180, 322), (.aturNapas, 88, 422), (.relaksasiOtot, 272, 422),
    ]

    var body: some View {
        ForEach(letak, id: \.aktivitas) { satu in
            TokohBerlabel(
                tokoh: satu.aktivitas.karakter, judul: satu.aktivitas.nama, lebar: 92, turun: 86.3
            ) { buka(satu.aktivitas) }
            .frame(width: 120)
            .offset(x: satu.x, y: satu.y)
        }
    }
}

private struct KarakterLuring: View {
    let buka: (Aktivitas) -> Void

    var body: some View {
        TokohUtama(tokoh: .sekitar, judul: Aktivitas.amatiSekitar.nama, lebar: 190) { buka(.amatiSekitar) }
            .offset(x: 91, y: 337.8)
        TokohBerlabel(tokoh: .jurnal, judul: Aktivitas.jurnal.nama, lebar: 76, turun: 71.7) { buka(.jurnal) }
            .frame(width: 111)
            .offset(x: 14, y: 428)
        TokohBerlabel(tokoh: .suara, judul: Aktivitas.suaraTenang.nama, lebar: 84, turun: 79) {
            buka(.suaraTenang)
        }
        .frame(width: 96)
        .offset(x: 278, y: 424)
    }
}
