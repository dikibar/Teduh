import SwiftUI

/// Roda angka yang berhenti di tengah, untuk jam dan menit. Sorotannya digambar oleh layar yang memakainya.
struct RodaAngka: View {
    static let tinggiBaris: CGFloat = 44
    let judul: LocalizedStringResource
    let pilihan: [Int]
    @Binding var nilai: Int
    /// Kosong sampai rodanya tampil. Letak yang diisi sejak awal diabaikan ScrollView.
    @State private var letak: Int?

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(pilihan, id: \.self) { angka in
                    let jarak = jarak(angka)
                    Text(angka, format: .number.precision(.integerLength(2)))
                        .font(.title2.weight(jarak == 0 ? .bold : .medium))
                        .monospacedDigit()
                        .scaleEffect(jarak == 0 ? 1.3 : 1)
                        .foregroundStyle(
                            jarak == 0
                                ? Color(.diAtasLavender) : jarak == 1 ? Color(.teksUtama) : Color(.teksKedua)
                        )
                        .frame(maxWidth: .infinity, minHeight: Self.tinggiBaris, maxHeight: Self.tinggiBaris)
                        .contentShape(.rect)
                        .onTapGesture { withAnimation(.geser) { letak = angka } }
                }
            }
            .scrollTargetLayout()
            .animation(.pilih, value: nilai)
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $letak, anchor: .center)
        .contentMargins(.vertical, Self.tinggiBaris * 2, for: .scrollContent)
        .frame(height: Self.tinggiBaris * 5)
        .onAppear { letak = nilai }
        .onChange(of: letak) { _, baru in if let baru { nilai = baru } }
        .sensoryFeedback(.selection, trigger: nilai)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(judul))
        .accessibilityValue(Text(nilai, format: .number))
        .accessibilityAdjustableAction { arah in
            switch arah {
            case .increment: geser(1)
            case .decrement: geser(-1)
            @unknown default: break
            }
        }
    }

    private func jarak(_ angka: Int) -> Int {
        guard let satu = pilihan.firstIndex(of: angka), let dua = pilihan.firstIndex(of: nilai) else {
            return pilihan.count
        }
        return abs(satu - dua)
    }

    private func geser(_ langkah: Int) {
        guard let kini = pilihan.firstIndex(of: nilai), pilihan.indices.contains(kini + langkah) else {
            return
        }
        letak = pilihan[kini + langkah]
    }
}
