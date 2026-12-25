import SwiftUI

extension View {
    /// Lembar setinggi isinya, dengan pegangan di atas.
    func lembar<Isi: View>(_ tampil: Binding<Bool>, @ViewBuilder isi: @escaping () -> Isi) -> some View {
        sheet(isPresented: tampil) { IsiLembar(isi: isi) }
    }

    /// Untuk lembar tentang satu data. Isinya selalu data yang baru dipilih.
    func lembar<Data: Identifiable, Isi: View>(
        _ data: Binding<Data?>, @ViewBuilder isi: @escaping (Data) -> Isi
    ) -> some View {
        sheet(item: data) { satu in IsiLembar { isi(satu) } }
    }
}

private struct IsiLembar<Isi: View>: View {
    @State private var tinggi: CGFloat = 480
    @ViewBuilder let isi: () -> Isi

    var body: some View {
        ScrollView {
            isi()
                .padding(.horizontal, 20)
                .padding(.top, 36)
                .padding(.bottom, 8)
                .onGeometryChange(for: CGFloat.self) {
                    $0.size.height
                } action: {
                    tinggi = $0
                }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents([.height(tinggi)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(36)
        .presentationBackground(Color(.latarTeduh))
    }
}
