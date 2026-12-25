import SwiftUI
import TeduhCore

struct RitmeSendiriView: View {
    @State private var ritme: RitmeBuatan
    let kembali: () -> Void
    /// `nil` berarti tanpa hitungan.
    let mulai: (RitmeBuatan?) -> Void

    init(awal: RitmeBuatan, kembali: @escaping () -> Void, mulai: @escaping (RitmeBuatan?) -> Void) {
        _ritme = State(initialValue: awal)
        self.kembali = kembali
        self.mulai = mulai
    }

    var body: some View {
        LayarSesi(judul: "Ritme napas", tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Cari yang paling enak buatmu").gayaJudul()
                    Text("Nggak ada ritme yang paling benar.")
                        .font(.body)
                        .foregroundStyle(Color(.teksKedua))
                }
                .padding(.horizontal, 8)
                PasanganKartu {
                    KartuDetik(
                        judul: "Tarik", detik: ritme.tarik, batas: RitmeBuatan.batasTarik,
                        warna: Color(.lavender), warnaTeks: Color(.diAtasLavender)
                    ) { ritme.ubahTarik($0) }
                    KartuDetik(
                        judul: "Hembus", detik: ritme.hembus, batas: RitmeBuatan.batasHembus,
                        warna: Color(.langitJurnal), warnaTeks: Color(.diAtasLangit)
                    ) { ritme.ubahHembus($0) }
                }
                GelombangNapas(ritme: ritme)
                    .padding(.horizontal, 22)
                    .frame(height: 120)
                    .kartu(radius: Ukuran.radiusBesar)
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            Spacer(minLength: 14)
            BarisInfo(
                gambar: .ikonInfo,
                teks: Text("Kalau pusing atau sesak, balik ke napas biasa dan berhenti dulu.")
            )
            .padding(.horizontal, 28)
        } bawah: {
            Button {
                mulai(ritme)
            } label: {
                LabelPil(judul: "Coba ritme ini", gambar: .ikonPlay)
            }
            .buttonStyle(.pilTinta)
            Button("Tanpa hitungan saja") { mulai(nil) }.buttonStyle(.pilTenang)
        }
        .sensoryFeedback(.selection, trigger: ritme)
    }
}

private struct PasanganKartu<Isi: View>: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    @ViewBuilder let isi: Isi

    var body: some View {
        let susunan =
            ukuranTeks.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        susunan { isi }
    }
}

private struct KartuDetik: View {
    @ScaledMetric(relativeTo: .largeTitle) private var ukuran = 62.0
    let judul: LocalizedStringResource
    let detik: Int
    let batas: ClosedRange<Int>
    let warna: Color
    let warnaTeks: Color
    let ubah: (Int) -> Void

    var body: some View {
        VStack(spacing: 10) {
            Text(judul).font(.body.weight(.medium)).foregroundStyle(warnaTeks)
            VStack(spacing: 4) {
                Text(detik, format: .number)
                    .font(.system(size: min(ukuran, 80), weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(Color(.teksUtama))
                    .contentTransition(.numericText(value: Double(detik)))
                Text("detik").font(.subheadline).foregroundStyle(warnaTeks)
            }
            HStack(spacing: 8) {
                tombol("minus", -1, aktif: detik > batas.lowerBound)
                tombol("plus", 1, aktif: detik < batas.upperBound)
            }
        }
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity)
        .background(warna, in: .rect(cornerRadius: Ukuran.radiusBesar))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(judul))
        .accessibilityValue(Text("\(detik) detik"))
        .accessibilityAdjustableAction { arah in
            switch arah {
            case .increment: ubah(1)
            case .decrement: ubah(-1)
            @unknown default: break
            }
        }
    }

    private func tombol(_ simbol: String, _ selisih: Int, aktif: Bool) -> some View {
        Button {
            withAnimation(.pilih) { ubah(selisih) }
        } label: {
            Image(systemName: simbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color(.teksUtama).opacity(aktif ? 1 : 0.3))
                .frame(width: 52, height: 52)
                .background(Color(.latarTeduh), in: .circle)
        }
        .buttonStyle(.tekan)
        .disabled(!aktif)
    }
}

/// Dua napas sebagai gelombang. Titiknya berjalan dengan ritme yang sedang diatur.
private struct GelombangNapas: View {
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    let ritme: RitmeBuatan
    @State private var mulai = Date.now

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: kurangiGerak)) { waktu in
            let tarik = Double(ritme.tarik)
            let panjang = 2 * (tarik + Double(ritme.hembus))
            let letak =
                kurangiGerak
                ? tarik / panjang
                : waktu.date.timeIntervalSince(mulai).truncatingRemainder(dividingBy: panjang) / panjang
            ZStack {
                Gelombang(bagianTarik: tarik / (panjang / 2))
                    .stroke(Color(.titikDetak), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                Gelombang(bagianTarik: tarik / (panjang / 2), sampai: letak)
                    .stroke(Color(.violet), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                GeometryReader { ruang in
                    Circle()
                        .fill(Color(.violet))
                        .strokeBorder(.white, lineWidth: 3)
                        .frame(width: 21, height: 21)
                        .position(Gelombang.titik(letak, tarik / (panjang / 2), di: ruang.size))
                }
            }
            .frame(height: 52)
            .frame(maxHeight: .infinity)
        }
        .accessibilityHidden(true)
    }
}

private nonisolated struct Gelombang: Shape {
    let bagianTarik: Double
    var sampai = 1.0

    func path(in kotak: CGRect) -> Path {
        Path { jalur in
            jalur.move(to: Self.titik(0, bagianTarik, di: kotak.size))
            for nomor in stride(from: 1.0, through: max(1, 120 * sampai), by: 1) {
                jalur.addLine(to: Self.titik(min(sampai, nomor / 120), bagianTarik, di: kotak.size))
            }
        }
    }

    static func titik(_ letak: Double, _ bagianTarik: Double, di ukuran: CGSize) -> CGPoint {
        let napas = (letak * 2).truncatingRemainder(dividingBy: 1)
        let naik =
            napas < bagianTarik
            ? napas / bagianTarik : 1 - (napas - bagianTarik) / max(0.001, 1 - bagianTarik)
        let tinggi = letak >= 1 ? 0 : (1 - cos(.pi * naik)) / 2
        return CGPoint(x: letak * ukuran.width, y: ukuran.height * (1 - tinggi))
    }
}
