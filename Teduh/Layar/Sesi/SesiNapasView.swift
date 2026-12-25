import SwiftUI
import TeduhCore

struct SesiNapasView: View {
    @State var jam: PenghitungSesi
    let tutup: (HasilSesi?) -> Void
    let selesai: (HasilSesi) -> Void
    @State private var mulai = Date.now
    @State private var panduan = PanduanSuara()

    var body: some View {
        LayarSesi(judul: "Latihan napas", awan: true, tutup: { tutup(hasil(.terputus)) }) {
            if jam.ritme != .sendiri { TombolPanduanSuara(panduan: panduan) }
        } isi: {
            Text(jam.ritme.label)
                .font(.subheadline)
                .foregroundStyle(Color(.diAtasLavender))
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(Color(.lavender), in: .rect(cornerRadius: 17))
            IsiNapas(jam: jam, panduan: panduan)
        } bawah: {
            KendaliJeda(dijeda: jam.dijeda, judulLain: "Akhiri", ubah: ubahJeda) {
                selesai(hasil(.terputus))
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

    private var berhitung: Bool { jam.ritme != .sendiri }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { konteks in
            let fase = jam.fase(pada: konteks.date)
            VStack(spacing: 8) {
                if !ukuranTeks.isAccessibilitySize {
                    KarakterBernapas(jam: jam)
                }
                PenunjukWaktu(
                    judul: jam.dijeda
                        ? "Latihan dijeda" : berhitung ? fase.arahan : "Ikuti napasmu sendiri",
                    sisa: jam.sisa(pada: konteks.date))
                Spacer(minLength: 8)
                KartuPetunjuk()
            }
            .sensoryFeedback(.impact(flexibility: .soft), trigger: fase) { _, _ in berhitung && !jam.dijeda }
            .onChange(of: fase, initial: true) { _, baru in
                if berhitung, !jam.dijeda { panduan.ucapkan(baru.arahanPendek) }
            }
        }
    }
}

private struct KarakterBernapas: View {
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    let jam: PenghitungSesi

    var body: some View {
        let diam = kurangiGerak || jam.ritme == .sendiri
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: jam.dijeda || diam)) { konteks in
            let isi = diam ? 0.75 : jam.pengembangan(pada: konteks.date)
            Image(.karakterNapas)
                .resizable()
                .scaledToFit()
                .scaleEffect(0.9 + 0.13 * isi)
                .offset(y: 6 - 12 * isi)
        }
        .frame(maxHeight: 360)
        .accessibilityHidden(true)
    }
}

private struct KartuPetunjuk: View {
    var body: some View {
        HStack(spacing: 22) {
            Image(.ikonWind)
                .resizable()
                .frame(width: 38, height: 38)
                .foregroundStyle(Color(.ikonAngin))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text("Biarkan bahumu turun.")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Color(.teksUtama))
                Text("Ikuti ritme yang enak buatmu.")
                    .gayaKeterangan()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 20)
        .kartu(radius: Ukuran.radiusSorotan)
        .padding(.horizontal, 20)
    }
}
