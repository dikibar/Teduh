import SwiftUI
import TeduhCore

/// Jeda dan tombol kedua selalu terjangkau (R2).
struct KendaliJeda: View {
    let dijeda: Bool
    let judulLain: LocalizedStringKey
    let ubah: () -> Void
    let lain: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) { isi }
            VStack(spacing: 8) { isi }
        }
    }

    @ViewBuilder private var isi: some View {
        Button(action: ubah) {
            LabelPil(judul: dijeda ? "Lanjut" : "Jeda", gambar: dijeda ? .ikonPlay : .ikonPause)
        }
        .buttonStyle(.pilTinta)
        Button(judulLain, action: lain).buttonStyle(.pilGaris)
    }
}

/// Arahan besar dengan hitungan di bawahnya. Hitungan bisa disembunyikan.
struct PenunjukWaktu: View {
    @ScaledMetric(relativeTo: .largeTitle) private var ukuranWaktu = 62.0
    @AppStorage("tampilkanSisaWaktu") private var tampilkanWaktu = true
    let judul: LocalizedStringResource
    let sisa: TimeInterval

    private var detik: Int { Int(sisa.rounded(.up)) }

    var body: some View {
        VStack(spacing: 4) {
            Text(judul)
                .font(.title2.weight(.medium))
                .foregroundStyle(Color(.teksUtama))
            if tampilkanWaktu {
                Text(Duration.seconds(detik), format: .time(pattern: .minuteSecond(padMinuteToLength: 2)))
                    .font(.system(size: min(ukuranWaktu, 80), weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(Color(.teksUtama))
                    .accessibilityLabel("Sisa waktu \(detik) detik")
            }
            Button(tampilkanWaktu ? "Sembunyikan waktu" : "Tampilkan waktu") { tampilkanWaktu.toggle() }
                .gayaKeterangan()
                .frame(minHeight: 44)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 20)
    }
}
