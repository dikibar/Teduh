import SwiftUI
import TeduhCore

struct HapusJurnalView: View {
    @Environment(\.dismiss) private var tutup
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let tanggal: String
    let hapus: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 18) {
                    if !ukuranTeks.isAccessibilitySize {
                        Image(.tokohJurnal).resizable().scaledToFit().frame(height: 88).accessibilityHidden(
                            true)
                    }
                    JudulTengah(
                        judul: Text("Hapus jurnal \(tanggal)?"),
                        keterangan: Text("Jurnal ini hilang dari iPhone dan tidak bisa dikembalikan."))
                }
                .padding(.horizontal, 20)
                .padding(.top, 36)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 10) {
                Button("Hapus jurnal") {
                    tutup()
                    hapus()
                }
                .buttonStyle(.pilTinta)
                Button("Batal") { tutup() }.buttonStyle(.pilGaris)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Color(.latarTeduh))
        .presentationDetents([.height(430), .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(36)
    }
}
