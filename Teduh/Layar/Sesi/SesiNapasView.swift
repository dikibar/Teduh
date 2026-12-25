import SwiftUI
import TeduhCore

struct SesiNapasView: View {
    @State var jam: PenghitungSesi
    let tutup: (HasilSesi?) -> Void
    let selesai: (HasilSesi) -> Void
    let berhenti: (HasilSesi, SesudahBerhenti) -> Void
    @State private var mulai = Date.now
    @State private var panduan = PanduanSuara()
    @State private var nggakNyaman = false

    var body: some View {
        LayarSesi(judul: "Latihan napas", latar: .awan, tutup: { tutup(hasil(.terputus)) }) {
            if jam.berhitung { TombolPanduanSuara(panduan: panduan) }
        } isi: {
            Text(jam.ritme.label)
                .font(.subheadline)
                .foregroundStyle(Color(.diAtasLavender))
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(Color(.lavender), in: .rect(cornerRadius: 17))
                .padding(.top, 2)
            IsiNapas(jam: jam, panduan: panduan)
        } bawah: {
            KendaliJeda(dijeda: jam.dijeda, judulLain: "Akhiri", ubah: ubahJeda) {
                selesai(hasil(.terputus))
            }
            Button("Ini malah bikin nggak nyaman") {
                jam.jeda(pada: .now)
                nggakNyaman = true
            }
            .buttonStyle(.pilTenang)
        }
        .lembar($nggakNyaman) {
            LembarNggakNyaman { tujuan in
                nggakNyaman = false
                if let tujuan { berhenti(hasil(.terputus), tujuan) } else { jam.lanjut(pada: .now) }
            }
        }
        .task(id: jam) { await tungguHabis() }
        .menjagaSesi(berjalan: !jam.dijeda) { jam.jeda(pada: .now) }
        .onDisappear { panduan.diam() }
    }

    private func hasil(_ status: StatusSesi) -> HasilSesi {
        HasilSesi(mulai: mulai, durasi: jam.terpakai(pada: .now), status: status)
    }

    private func ubahJeda() {
        jam.dijeda ? jam.lanjut(pada: .now) : jam.jeda(pada: .now)
    }

    private func tungguHabis() async {
        guard !jam.dijeda, await WaktuSesi.sampaiHabis({ jam.sisa(pada: .now) }) else { return }
        selesai(hasil(.selesai))
    }
}

private struct IsiNapas: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let jam: PenghitungSesi
    let panduan: PanduanSuara

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { konteks in
            let fase = jam.fase(pada: konteks.date)
            VStack(spacing: 2) {
                if !ukuranTeks.isAccessibilitySize {
                    TemanBernapas(jam: jam)
                        .layoutPriority(-1)
                }
                Spacer(minLength: 8)
                PenunjukWaktu(
                    judul: jam.dijeda
                        ? "Lagi dijeda" : jam.berhitung ? fase.arahan : "Ikuti napasmu sendiri",
                    sisa: jam.sisa(pada: konteks.date))
                Text(jam.dijeda ? "Lanjut kapan pun kamu siap." : "Ikuti ritme yang enak buatmu.")
                    .gayaKeterangan()
                    .contentTransition(.opacity)
                    .animation(.jedaSesi, value: jam.dijeda)
            }
            .sensoryFeedback(.impact(flexibility: .soft), trigger: fase) { _, _ in
                jam.berhitung && !jam.dijeda
            }
            .onChange(of: fase, initial: true) { _, baru in
                if jam.berhitung, !jam.dijeda { panduan.ucapkan(baru.arahanPendek) }
            }
        }
    }
}

/// Mengembang dan mengempis menurut jam sesi. Tanpa hitungan, karakternya diam supaya tidak mendikte napas.
private struct TemanBernapas: View {
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    let jam: PenghitungSesi

    var body: some View {
        let diam = kurangiGerak || !jam.berhitung
        TimelineView(.animation(minimumInterval: 1 / 30, paused: jam.dijeda || diam)) { konteks in
            GambarGerak(
                lukisan: Karakter.teman.lukisan,
                cara: diam ? .diam : .pose(dari: 0, ke: 1, bagian: jam.pengembangan(pada: konteks.date)))
        }
        .frame(maxWidth: .infinity, maxHeight: 420)
        .accessibilityHidden(true)
    }
}
