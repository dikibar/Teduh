import SwiftUI
import TeduhCore

struct TombolMulaiAjakan: View {
    let ajakan: Ajakan.ID
    let aktivitas: Aktivitas

    var body: some View {
        NavigationLink(value: Tujuan.dariAjakan(ajakan, aktivitas)) {
            HStack(spacing: 6) {
                Image(.ikonPlay).resizable().frame(width: 16, height: 16).accessibilityHidden(true)
                Text(aktivitas.nama)
            }
        }
        .buttonStyle(.krem)
        .accessibilityLabel("Mulai \(String(localized: aktivitas.nama))")
    }
}
