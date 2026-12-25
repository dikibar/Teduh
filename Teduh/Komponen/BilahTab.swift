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
    @Binding var terpilih: TabUtama

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabUtama.allCases) { tab in
                TombolTab(tab: tab, aktif: tab == terpilih) { terpilih = tab }
            }
        }
        .padding(.top, 5)
        .padding(.horizontal, 8)
        .background {
            UnevenRoundedRectangle(
                topLeadingRadius: 36, bottomLeadingRadius: 32, bottomTrailingRadius: 32, topTrailingRadius: 36
            )
            .fill(Color(.lembut))
            .padding(.bottom, 4)
            .ignoresSafeArea(edges: .bottom)
        }
        .padding(.horizontal, 8)
        .background {
            // Isi yang digulir tidak mengintip di bawah sudut bilah.
            Color(.latarTeduh).padding(.top, 40).ignoresSafeArea(edges: .bottom)
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }
}

private struct TombolTab: View {
    let tab: TabUtama
    let aktif: Bool
    let aksi: () -> Void

    var body: some View {
        Button(action: aksi) {
            VStack(spacing: aktif ? 0 : 3) {
                Image(tab.ikon)
                    .resizable()
                    .frame(width: aktif ? 22 : 26, height: aktif ? 22 : 26)
                    .foregroundStyle(aktif ? Color(.diAtasTinta) : Color(.teksKedua))
                    .frame(width: aktif ? 40 : 26, height: aktif ? 40 : 26)
                    .background(aktif ? Color(.tinta) : .clear, in: .circle)
                Text(tab.judul)
                    .font(.footnote.weight(aktif ? .semibold : .medium))
                    .foregroundStyle(aktif ? Color(.teksUtama) : Color(.teksKedua))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: 62)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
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
}
