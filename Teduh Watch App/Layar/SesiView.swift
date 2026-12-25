import SwiftUI
import TeduhCore

/// Rancangan satu sesi: latihan, lalu tanggapan. Pencatatan, getaran, dan batas 60 detik dibuat di Langkah 4.
struct SesiView: View {
    @Environment(\.dismiss) private var tutup
    @State private var aktivitas: Aktivitas
    @State private var sudahSelesai = false

    init(aktivitasAwal: Aktivitas) {
        _aktivitas = State(initialValue: aktivitasAwal)
    }

    var body: some View {
        if sudahSelesai {
            UmpanBalikView { _ in tutup() }
        } else {
            LatihanView(aktivitas: aktivitas)
                .safeAreaInset(edge: .bottom) {
                    KendaliSesi(
                        ganti: { aktivitas = aktivitas == .aturNapas ? .amatiSekitar : .aturNapas },
                        selesai: { sudahSelesai = true }
                    )
                }
        }
    }
}

private struct LatihanView: View {
    let aktivitas: Aktivitas

    var body: some View {
        switch aktivitas {
        case .aturNapas: AturNapasView()
        case .amatiSekitar: AmatiSekitarView()
        }
    }
}

/// Selalu terlihat selama sesi (R2, R10). Beralih ke ikon bila teks tidak muat.
private struct KendaliSesi: View {
    let ganti: () -> Void
    let selesai: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            TombolKendali(ganti: ganti, selesai: selesai)
                .labelStyle(.titleOnly)
            TombolKendali(ganti: ganti, selesai: selesai)
                .labelStyle(.iconOnly)
        }
    }
}

private struct TombolKendali: View {
    let ganti: () -> Void
    let selesai: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Button(action: ganti) {
                Label("Ganti", systemImage: "arrow.left.arrow.right")
                    .fixedSize()
                    .frame(maxWidth: .infinity)
            }
            Button(action: selesai) {
                Label("Selesai", systemImage: "checkmark")
                    .fixedSize()
                    .frame(maxWidth: .infinity)
            }
        }
        .buttonStyle(.bordered)
        .font(.footnote.weight(.semibold))
        .padding(.horizontal, 4)
        .padding(.top, 4)
        // Buram, supaya teks yang tergulir tidak terbaca di balik tombol.
        .background(.black)
    }
}

#Preview("Atur napas") {
    NavigationStack { SesiView(aktivitasAwal: .aturNapas) }
}

#Preview("Amati sekitar") {
    NavigationStack { SesiView(aktivitasAwal: .amatiSekitar) }
}
