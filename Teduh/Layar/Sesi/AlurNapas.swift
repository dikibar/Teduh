import SwiftUI
import TeduhCore

struct AlurNapas: View {
    let tutup: (HasilSesi?) -> Void
    let selesai: (HasilSesi) -> Void
    @AppStorage("ritmeNapas") private var ritme = RitmeNapas.lembut
    @AppStorage("menitNapas") private var menit = 3
    @State private var jam: PenghitungSesi?

    var body: some View {
        if let jam {
            SesiNapasView(jam: jam, tutup: tutup, selesai: selesai)
        } else {
            PilihRitmeView(
                ritme: $ritme, menit: $menit, tutup: { tutup(nil) },
                mulai: { jam = PenghitungSesi(durasi: Self.durasi(menit), ritme: ritme, mulai: .now) })
        }
    }

    private static func durasi(_ menit: Int) -> TimeInterval {
        #if DEBUG
            // Memendekkan sesi untuk uji: `-durasiSesi 5`.
            let uji = UserDefaults.standard.double(forKey: "durasiSesi")
            if uji > 0 { return uji }
        #endif
        return Double(menit) * 60
    }
}

private struct PilihRitmeView: View {
    @Binding var ritme: RitmeNapas
    @Binding var menit: Int
    let tutup: () -> Void
    let mulai: () -> Void

    var body: some View {
        LayarSesi(judul: "Latihan napas", warna: Color(.lavender), tutup: tutup) {
        } isi: {
            PanggungTokoh(tokoh: .tokohNapas, lebar: 162).padding(.top, -8)
            VStack(alignment: .leading, spacing: 9) {
                Text("Mau ritme yang mana?")
                    .font(.title.bold())
                    .foregroundStyle(Color(.teksUtama))
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                ForEach(RitmeNapas.allCases) { satu in
                    BarisPilihan(judul: satu.nama, keterangan: satu.rincian, terpilih: satu == ritme) {
                        ritme = satu
                    }
                }
                SusunanAlir {
                    ForEach([1, 3, 5], id: \.self) { satu in
                        Kepingan(judul: "\(satu) menit", terpilih: satu == menit) { menit = satu }
                    }
                }
                .padding(.top, 6)
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 12)
        } bawah: {
            Text("Kalau nggak nyaman, berhenti kapan saja boleh.")
                .font(.subheadline)
                .foregroundStyle(Color(.teksKedua))
                .multilineTextAlignment(.center)
            Button("Mulai latihan", action: mulai).buttonStyle(.pilTinta)
        }
    }
}

extension RitmeNapas {
    var nama: LocalizedStringResource {
        switch self {
        case .lembut: "Lembut"
        case .pelan: "Pelan"
        case .sendiri: "Ikuti napasku sendiri"
        }
    }

    fileprivate var rincian: LocalizedStringResource {
        self == .sendiri ? "Tanpa hitungan" : "Tarik \(Int(tarik)) detik, hembus \(Int(hembus)) detik"
    }

    fileprivate var label: LocalizedStringResource {
        switch self {
        case .lembut: "Ritme lembut"
        case .pelan: "Ritme pelan"
        case .sendiri: "Ritmemu sendiri"
        }
    }
}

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
        guard !jam.dijeda else { return }
        // Tanpa toleransi kecil, sistem boleh menunda beberapa detik setelah hitungan mencapai nol.
        while !jam.habis(pada: .now) {
            do {
                try await Task.sleep(for: .seconds(jam.sisa(pada: .now)), tolerance: .milliseconds(100))
            } catch { return }
        }
        selesai(hasil(.selesai))
    }
}

/// Jeda dan tombol kedua selalu terjangkau (R2).
struct KendaliJeda: View {
    let dijeda: Bool
    let judulLain: LocalizedStringKey
    let ubah: () -> Void
    let lain: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) { isi }
            VStack(spacing: 8) { isi }
        }
    }

    @ViewBuilder private var isi: some View {
        Button(action: ubah) {
            LabelPil(judul: dijeda ? "Lanjut" : "Jeda", gambar: dijeda ? .ikonPlay : .ikonPause)
        }
        .buttonStyle(.pilTinta)
        Button(judulLain, action: lain).buttonStyle(.pilGaris)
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

/// Arahan besar dengan hitungan di bawahnya. Hitungan bisa disembunyikan.
struct PenunjukWaktu: View {
    @ScaledMetric(relativeTo: .largeTitle) private var ukuranWaktu = 62.0
    @AppStorage("tampilkanSisaWaktu") private var tampilkanWaktu = true
    let judul: LocalizedStringResource
    let sisa: TimeInterval

    private var detik: Int { Int(sisa.rounded(.up)) }

    var body: some View {
        VStack(spacing: 4) {
            Text(judul)
                .font(.title2.weight(.medium))
                .foregroundStyle(Color(.teksUtama))
            if tampilkanWaktu {
                Text(Duration.seconds(detik), format: .time(pattern: .minuteSecond(padMinuteToLength: 2)))
                    .font(.system(size: min(ukuranWaktu, 80), weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(Color(.teksUtama))
                    .accessibilityLabel("Sisa waktu \(detik) detik")
            }
            Button(tampilkanWaktu ? "Sembunyikan waktu" : "Tampilkan waktu") { tampilkanWaktu.toggle() }
                .font(.subheadline)
                .foregroundStyle(Color(.teksKedua))
                .frame(minHeight: 44)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 20)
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
                    .font(.subheadline)
                    .foregroundStyle(Color(.teksKedua))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 20)
        .kartu(radius: 26)
        .padding(.horizontal, 20)
    }
}
