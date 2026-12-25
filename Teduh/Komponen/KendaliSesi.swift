import SwiftUI
import TeduhCore

/// Jeda dan tombol kedua selalu terjangkau (R2).
struct KendaliJeda: View {
    let dijeda: Bool
    let judulLain: LocalizedStringKey
    let ubah: () -> Void
    let lain: () -> Void

    var body: some View {
        PasanganPil(jarak: 10) {
            Button(action: ubah) {
                LabelPil(judul: dijeda ? "Lanjut" : "Jeda", gambar: dijeda ? .ikonPlay : .ikonPause)
                    .id(dijeda)
                    .transition(.opacity)
            }
            .buttonStyle(.pilTinta)
            .animation(.jedaSesi, value: dijeda)
            Button(judulLain, action: lain).buttonStyle(.pilGaris)
        }
        .sensoryFeedback(.selection, trigger: dijeda)
    }
}

/// Arahan besar dengan hitungan di bawahnya. Mengetuk hitungan menyembunyikannya, karena tidak semua orang tenang melihat waktu.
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
                .contentTransition(.opacity)
                .animation(.geser, value: String(localized: judul))
            Button {
                withAnimation(.pilih) { tampilkanWaktu.toggle() }
            } label: {
                if tampilkanWaktu {
                    Text(Duration.seconds(detik), format: .time(pattern: .minuteSecond(padMinuteToLength: 2)))
                        .font(.system(size: min(ukuranWaktu, 80), weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(Color(.teksUtama))
                } else {
                    Text("Tampilkan waktu").gayaKeterangan().frame(minHeight: 44)
                }
            }
            .buttonStyle(.tekan)
            .accessibilityLabel(tampilkanWaktu ? Text("Sisa waktu \(detik) detik") : Text("Tampilkan waktu"))
            .accessibilityHint(
                tampilkanWaktu ? Text("Ketuk dua kali untuk menyembunyikan waktu") : Text(verbatim: ""))
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 20)
    }
}
