import SwiftUI

/// Irama sementara: 4 detik per arah. Getaran dan irama akhir ditetapkan di Langkah 4.
struct AturNapasView: View {
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    @State private var menarik = false

    private static let lamaSatuArah = 4.0

    var body: some View {
        ScrollView {
            VStack(spacing: 2) {
                if !ukuranTeks.isAccessibilitySize {
                    KarakterNapas(
                        skala: kurangiGerak ? 1 : (menarik ? 1.12 : 0.88),
                        durasi: Self.lamaSatuArah
                    )
                }
                Text(menarik ? "Tarik napas" : "Buang napas")
                    .font(.headline)
                Text("Ikuti senyamannya saja.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
        .task {
            while !Task.isCancelled {
                menarik.toggle()
                try? await Task.sleep(for: .seconds(Self.lamaSatuArah))
            }
        }
    }
}

/// Karakter yang sama dengan layar sesi di iPhone.
private struct KarakterNapas: View {
    let skala: Double
    let durasi: Double

    var body: some View {
        Image(.karakterNapas)
            .resizable()
            .scaledToFit()
            .frame(height: 52)
            // Hanya skala yang dianimasikan, supaya posisi tidak ikut bergeser.
            .animation(.easeInOut(duration: durasi)) { $0.scaleEffect(skala) }
            .accessibilityHidden(true)
    }
}
