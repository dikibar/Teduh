import SwiftUI
import TeduhCore

/// Sesi latihan di iPhone, dari layar "Breathing space". Hasilnya belum disimpan (Langkah 5).
struct SesiLatihanView: View {
    @Environment(\.dismiss) private var tutup
    @Environment(\.scenePhase) private var keadaanAplikasi
    @State private var aktivitas: Aktivitas
    @State private var jam: PenghitungSesi
    @State private var selesai = false
    @AppStorage("getaranLatihan") private var getaran = true

    init(aktivitasAwal: Aktivitas, durasi: TimeInterval = PenghitungSesi.durasiBawaan) {
        _aktivitas = State(initialValue: aktivitasAwal)
        _jam = State(initialValue: PenghitungSesi(durasi: durasi, mulai: .now))
    }

    private var napasBerjalan: Bool { aktivitas == .aturNapas && !jam.dijeda && !selesai }

    var body: some View {
        Group {
            if selesai {
                TanggapanSesi(aktivitas: aktivitas) { _ in tutup() }
            } else {
                VStack(spacing: 0) {
                    KepalaSesi(aktivitas: aktivitas, getaran: $getaran) { tutup() }
                    IsiSesi(aktivitas: aktivitas, jam: jam, getaran: getaran)
                    KendaliSesi(
                        // Jeda hanya berarti bila ada waktu yang berjalan.
                        dijeda: aktivitas == .aturNapas ? jam.dijeda : nil,
                        jeda: { jam.dijeda ? jam.lanjut(pada: .now) : jam.jeda(pada: .now) },
                        ganti: {
                            aktivitas = aktivitas == .aturNapas ? .amatiSekitar : .aturNapas
                            jam = PenghitungSesi(durasi: jam.durasi, mulai: .now)
                        },
                        selesai: { selesai = true }
                    )
                }
                .task(id: jam) { await tungguHabis() }
            }
        }
        .background { LatarAwan() }
        // Layar tidak terkunci selagi arahan napas berjalan.
        .onChange(of: napasBerjalan, initial: true) { _, berjalan in
            UIApplication.shared.isIdleTimerDisabled = berjalan
        }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onChange(of: keadaanAplikasi) { _, baru in
            // Sesi yang terputus tidak dianggap selesai (R2). Pengguna melanjutkannya sendiri.
            if baru == .background, napasBerjalan { jam.jeda(pada: .now) }
        }
    }

    /// Amati sekitar tidak dibatasi waktu.
    private func tungguHabis() async {
        guard aktivitas == .aturNapas, !jam.dijeda else { return }
        // Tanpa toleransi kecil, sistem boleh menunda beberapa detik setelah hitungan mencapai nol.
        while !jam.habis(pada: .now) {
            do {
                try await Task.sleep(for: .seconds(jam.sisa(pada: .now)), tolerance: .milliseconds(100))
            } catch { return }
        }
        selesai = true
    }
}

private struct KepalaSesi: View {
    let aktivitas: Aktivitas
    @Binding var getaran: Bool
    let tutup: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            TombolBulat(judul: "Tutup latihan", gambar: Image(.ikonArrowLeft), aksi: tutup)
            Spacer(minLength: 8)
            VStack(spacing: 12) {
                Text(aktivitas.nama)
                    .font(.title3.bold())
                    .foregroundStyle(Color(.teksUtama))
                    .accessibilityAddTraits(.isHeader)
                Text(aktivitas == .aturNapas ? "Jeda 60 detik" : "Tanpa batas waktu")
                    .font(.subheadline)
                    .foregroundStyle(Color(.diAtasLavender))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(Color(.lavender), in: .rect(cornerRadius: 17))
            }
            .multilineTextAlignment(.center)
            .padding(.top, 10)
            Spacer(minLength: 8)
            if aktivitas == .aturNapas {
                TombolBulat(
                    judul: "Getaran",
                    gambar: Image(systemName: getaran ? "iphone.radiowaves.left.and.right" : "iphone.slash")
                        .symbolRenderingMode(.monochrome)
                ) { getaran.toggle() }
                .accessibilityValue(getaran ? Text("Aktif") : Text("Mati"))
            } else {
                // Menjaga judul tetap di tengah.
                Color.clear.frame(width: 52, height: 52)
            }
        }
        .padding(.horizontal, 20)
    }
}

private struct IsiSesi: View {
    let aktivitas: Aktivitas
    let jam: PenghitungSesi
    let getaran: Bool

    var body: some View {
        // Pada layar pendek atau teks besar, isi bisa digulir sementara kendali tetap di tempat.
        GeometryReader { ruang in
            ScrollView {
                Group {
                    switch aktivitas {
                    case .aturNapas: IsiAturNapas(jam: jam, getaran: getaran, tinggi: ruang.size.height)
                    case .amatiSekitar: IsiAmatiSekitar()
                    }
                }
                .frame(maxWidth: .infinity, minHeight: ruang.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

private struct IsiAturNapas: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let jam: PenghitungSesi
    let getaran: Bool
    let tinggi: CGFloat

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { konteks in
            let fase = jam.fase(pada: konteks.date)
            VStack(spacing: 8) {
                // Pada teks sangat besar, arahan dan waktu lebih penting daripada gambar.
                if !ukuranTeks.isAccessibilitySize {
                    KarakterBernapas(jam: jam)
                        .frame(maxHeight: max(180, tinggi - 270))
                }
                PenunjukNapas(
                    fase: fase, dijeda: jam.dijeda, sisa: Int(jam.sisa(pada: konteks.date).rounded(.up)))
                Spacer(minLength: 8)
                KartuPetunjuk()
            }
            .sensoryFeedback(.impact(flexibility: .soft), trigger: fase) { _, _ in getaran && !jam.dijeda }
            .onChange(of: fase) { _, baru in
                guard !jam.dijeda else { return }
                AccessibilityNotification.Announcement(AttributedString(localized: baru.arahan)).post()
            }
        }
    }
}

private struct KarakterBernapas: View {
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    let jam: PenghitungSesi

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: jam.dijeda || kurangiGerak)) { konteks in
            let isi = kurangiGerak ? 0.75 : jam.pengembangan(pada: konteks.date)
            Image(.karakterNapas)
                .resizable()
                .scaledToFit()
                .scaleEffect(0.9 + 0.13 * isi)
                .offset(y: 6 - 12 * isi)
        }
        .accessibilityHidden(true)
    }
}

private struct PenunjukNapas: View {
    @ScaledMetric(relativeTo: .largeTitle) private var ukuranWaktu = 62.0
    @AppStorage("tampilkanSisaWaktu") private var tampilkanWaktu = true
    let fase: FaseNapas
    let dijeda: Bool
    let sisa: Int

    var body: some View {
        VStack(spacing: 4) {
            Text(dijeda ? LocalizedStringResource("Latihan dijeda") : fase.arahan)
                .font(.title2.weight(.medium))
                .foregroundStyle(Color(.teksUtama))
            if tampilkanWaktu {
                Text(Duration.seconds(sisa), format: .time(pattern: .minuteSecond(padMinuteToLength: 2)))
                    .font(.system(size: min(ukuranWaktu, 80), weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(Color(.teksUtama))
                    .accessibilityLabel("Sisa waktu \(sisa) detik")
            }
            Button(tampilkanWaktu ? "Sembunyikan waktu" : "Tampilkan waktu") { tampilkanWaktu.toggle() }
                .font(.callout.weight(.medium))
                .foregroundStyle(.tint)
                .frame(minHeight: 44)
        }
        .multilineTextAlignment(.center)
    }
}

extension FaseNapas {
    fileprivate var arahan: LocalizedStringResource {
        switch self {
        case .tarik: "Tarik napas perlahan"
        case .buang: "Buang napas perlahan"
        }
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
                Text("Ikuti senyamannya saja.")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Color(.teksUtama))
                Text("Tidak perlu menahan napas.")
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

private struct IsiAmatiSekitar: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    @State private var arahan = Arahan.pilihBenda

    var body: some View {
        VStack(spacing: 24) {
            if !ukuranTeks.isAccessibilitySize {
                Image(.kartuSekitar)
                    .resizable()
                    .scaledToFit()
                    // Dasar bukit larut ke latar awan, bukan terpotong lurus.
                    .mask {
                        LinearGradient(
                            stops: [.init(color: .black, location: 0.8), .init(color: .clear, location: 1)],
                            startPoint: .top, endPoint: .bottom)
                    }
                    .accessibilityHidden(true)
            }
            Text(arahan.teks)
                .font(.title2.weight(.medium))
                .foregroundStyle(Color(.teksUtama))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
            Button("Arahan lain") { arahan = arahan.berikutnya }
                .font(.callout.weight(.medium))
                .foregroundStyle(.tint)
                .frame(minHeight: 44)
        }
        .padding(.vertical, 16)
    }
}

/// Ganti dan Selesai selalu terjangkau (R2). Susunannya memadat hanya bila teks tidak muat sebaris.
private struct KendaliSesi: View {
    let dijeda: Bool?
    let jeda: () -> Void
    let ganti: () -> Void
    let selesai: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                tombolJeda
                tombolLain
            }
            VStack(spacing: 8) {
                tombolJeda
                HStack(spacing: 8) { tombolLain }
            }
            VStack(spacing: 8) {
                tombolJeda
                tombolLain
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 8)
    }

    @ViewBuilder private var tombolJeda: some View {
        if let dijeda {
            Button(action: jeda) {
                HStack(spacing: 8) {
                    if dijeda {
                        Image(systemName: "play.fill")
                    } else {
                        Image(.ikonPause).resizable().frame(width: 22, height: 22)
                    }
                    Text(dijeda ? "Lanjut" : "Jeda")
                }
            }
            .buttonStyle(.pilTinta)
        }
    }

    @ViewBuilder private var tombolLain: some View {
        Button("Ganti", action: ganti).buttonStyle(.pilGaris)
        Button("Selesai", action: selesai).buttonStyle(dijeda == nil ? .pilTinta : .pilGaris)
    }
}

/// Tidak pernah menghalangi: bisa dilewati.
private struct TanggapanSesi: View {
    let aktivitas: Aktivitas
    let kirim: (Respons) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Image(aktivitas == .aturNapas ? .karakterNapas : .kartuSekitar)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 260)
                    .accessibilityHidden(true)
                Text("Bagaimana tadi?")
                    .font(.title.bold())
                    .foregroundStyle(Color(.teksUtama))
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, 12)
                Button("Membantu") { kirim(.membantu) }.buttonStyle(.pilTinta)
                Button("Kurang cocok") { kirim(.kurangCocok) }.buttonStyle(.pilGaris)
                Button("Lewati") { kirim(.dilewati) }
                    .font(.callout.weight(.medium))
                    .foregroundStyle(.tint)
                    .frame(maxWidth: .infinity, minHeight: 56)
            }
            .padding(20)
        }
        .defaultScrollAnchor(.center)
    }
}

#Preview("Atur napas") { SesiLatihanView(aktivitasAwal: .aturNapas) }
#Preview("Amati sekitar") { SesiLatihanView(aktivitasAwal: .amatiSekitar) }
