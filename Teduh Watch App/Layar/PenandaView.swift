import SwiftUI

/// Rancangan konfirmasi penanda (R3). Penyimpanan yang sebenarnya dibuat di Langkah 4.
struct PenandaView: View {
    @Environment(\.dismiss) private var tutup
    let waktu: Date

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Image(systemName: "bookmark.fill")
                    .font(.title2)
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)
                Text("Ditandai pukul \(waktu, format: .dateTime.hour().minute())")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                Button("Selesai") { tutup() }
                    .buttonStyle(.bordered)
                Button("Urungkan") { tutup() }
                    .buttonStyle(.plain)
                    .foregroundStyle(.tint)
                    .frame(maxWidth: .infinity, minHeight: 36)
            }
        }
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    NavigationStack { PenandaView(waktu: .now) }
}
