import SwiftUI

enum TabUtama: CaseIterable, Identifiable {
    case beranda, latihan, tinjauan, profil

    var id: Self { self }

    var judul: LocalizedStringKey {
        switch self {
        case .beranda: "Beranda"
        case .latihan: "Latihan"
        case .tinjauan: "Tinjauan"
        case .profil: "Profil"
        }
    }

    var ikon: ImageResource {
        switch self {
        case .beranda: .ikonHome
        case .latihan: .ikonLeaf
        case .tinjauan: .ikonInsights
        case .profil: .ikonProfile
        }
    }
}

/// Bilah tab melayang dari Figma. TabView tetap menyimpan keadaan tiap tab; hanya bilahnya yang diganti.
struct BilahTab: View {
    static let tinggi: CGFloat = 62
    fileprivate static func jarakTepi(_ jarakAman: CGFloat) -> CGFloat { jarakAman > 0 ? 22 : 10 }

    @Binding var terpilih: TabUtama
    /// Di atas adegan malam, bilah ikut gelap.
    var malam = false
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    @Namespace private var ruangPenanda

    var body: some View {
        HStack(spacing: 3) {
            ForEach(TabUtama.allCases) { tab in
                TombolTab(tab: tab, aktif: tab == terpilih, malam: malam, ruangPenanda: ruangPenanda) {
                    withAnimation(kurangiGerak ? nil : .penandaTab) { terpilih = tab }
                }
            }
        }
        .padding(.horizontal, 8)
        .frame(height: Self.tinggi)
        .background(malam ? Color(.malam) : Color(.lembut), in: .capsule)
        .shadow(color: Color(.bayangTab).opacity(0.16), radius: 12, y: 8)
        .animation(.adegan, value: malam)
        .padding(.horizontal, 16)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }
}

extension View {
    /// Memberi ruang di dasar gulungan supaya isi terakhir tidak tertutup bilah tab yang melayang.
    /// Dipasang di dalam `NavigationStack`, karena jarak aman dari luar tidak sampai ke isinya di iOS 18.
    func diAtasBilahTab() -> some View {
        safeAreaPadding(.bottom, BilahTab.tinggi + 10)
    }

    /// Untuk layar tanpa gulungan: isinya tepat 10 pt di atas bilah.
    func ruangBilahTab() -> some View { modifier(RuangBilahTab()) }

    /// Melayangkan bilah tab 22 pt dari tepi layar, atau 10 pt pada iPhone dengan tombol Home.
    /// Di halaman dalam bilahnya turun, supaya tidak menutupi tombol di dasar.
    func bilahTab(_ bilah: BilahTab, tampil: Bool) -> some View {
        overlay {
            GeometryReader { ruang in
                bilah
                    .offset(y: tampil ? 0 : BilahTab.tinggi * 2)
                    .opacity(tampil ? 1 : 0)
                    .animation(.geser, value: tampil)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, BilahTab.jarakTepi(ruang.safeAreaInsets.bottom))
                    .ignoresSafeArea(edges: .bottom)
            }
            .ignoresSafeArea(.keyboard)
            .allowsHitTesting(tampil)
            .accessibilityHidden(!tampil)
        }
    }
}

private struct RuangBilahTab: ViewModifier {
    @State private var jarakAman: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .padding(.bottom, BilahTab.tinggi + 10 + BilahTab.jarakTepi(jarakAman) - jarakAman)
            .onGeometryChange(for: CGFloat.self) {
                $0.safeAreaInsets.bottom
            } action: {
                jarakAman = $0
            }
    }
}

private struct TombolTab: View {
    let tab: TabUtama
    let aktif: Bool
    let malam: Bool
    let ruangPenanda: Namespace.ID
    let aksi: () -> Void

    var body: some View {
        Button(action: aksi) {
            VStack(spacing: 1) {
                Image(tab.ikon)
                    .resizable()
                    .frame(width: 22, height: 22)
                    .foregroundStyle(warnaIkon)
                    .frame(width: 34, height: 34)
                    .background {
                        if aktif {
                            Circle()
                                .fill(malam ? Color(.latarTeduh) : Color(.tinta))
                                .matchedGeometryEffect(id: "penanda", in: ruangPenanda)
                        }
                    }
                Text(tab.judul)
                    .font(.footnote.weight(aktif ? .semibold : .medium))
                    .foregroundStyle(warnaTeks)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.tekan)
        // Seperti bilah tab bawaan: label tidak membesar, tetapi tahan lama menampilkannya besar.
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityShowsLargeContentViewer {
            Image(tab.ikon)
            Text(tab.judul)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tab.judul)
        .accessibilityAddTraits(aktif ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction(.default, aksi)
    }

    private var warnaIkon: Color {
        if aktif { return malam ? Color(.teksUtama) : Color(.diAtasTinta) }
        return malam ? Color(.teksMalam) : Color(.teksKedua)
    }

    private var warnaTeks: Color {
        if aktif { return malam ? Color(.diAtasTinta) : Color(.teksUtama) }
        return malam ? Color(.teksMalam) : Color(.teksKedua)
    }
}
