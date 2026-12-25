import SwiftUI
import TeduhCore

/// Mengamati sekitar 5-4-3-2-1, tanpa batas waktu.
struct SesiSekitarView: View {
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    let tutup: (HasilSesi?) -> Void
    let selesai: (HasilSesi) -> Void
    @State private var sesi = SesiSekitar()
    @State private var jam = PenghitungSesi(durasi: 3600, mulai: .now)
    @State private var mulai = Date.now
    @State private var panduan = PanduanSuara()

    var body: some View {
        LayarSesi(judul: "Amati sekitar", warna: Color(.langitSekitar), tutup: { tutup(hasil(.terputus)) }) {
            TombolPanduanSuara(panduan: panduan)
        } isi: {
            KemajuanIndra(kini: sesi.indra).padding(.top, 8)
            Spacer(minLength: 16)
            PanggungTokoh(tokoh: .sekitar, lebar: 210)
            Spacer(minLength: 24)
            // Setiap indra datang dari kanan, seperti layar baru.
            VStack(spacing: 8) {
                Text(sesi.indra.arahan)
                    .gayaJudul()
                Text(sesi.indra.rincian)
                    .font(.body)
                    .foregroundStyle(Color(.teksKedua))
                LingkaranTemuan(jumlah: sesi.indra.jumlah, temuan: sesi.temuan) { sesi.ketuk($0) }
                    .padding(.top, 14)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 28)
            .padding(.bottom, 12)
            .id(sesi.indra)
            .transition(
                kurangiGerak
                    ? .opacity
                    : .asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)))
        } bawah: {
            VStack(spacing: 8) {
                Button {
                    maju { $0.lanjut() }
                } label: {
                    Text(sesi.indra.lanjut)
                }
                .buttonStyle(.pilTinta)
                Button("Lewati langkah ini") { maju { $0.lewati() } }.buttonStyle(.pilTenang)
            }
        }
        .onChange(of: sesi.indra, initial: true) { _, baru in panduan.ucapkan(baru.arahan) }
        .menjagaSesi(berjalan: !jam.dijeda) { jam.jeda(pada: .now) }
        // Tidak ada tombol lanjut di sini, jadi hitungan berjalan lagi saat aplikasi dibuka.
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) {
            _ in
            jam.lanjut(pada: .now)
        }
        .onDisappear { panduan.diam() }
    }

    private func maju(_ ubah: (inout SesiSekitar) -> Void) {
        withAnimation(kurangiGerak ? .larutSingkat : .geser) { ubah(&sesi) }
        // Melewati semua langkah belum berarti berlatih sampai selesai.
        if sesi.selesai { selesai(hasil(sesi.dijalani > 0 ? .selesai : .terputus)) }
    }

    private func hasil(_ status: StatusSesi) -> HasilSesi {
        HasilSesi(mulai: mulai, durasi: jam.terpakai(pada: .now), status: status)
    }
}

private struct KemajuanIndra: View {
    let kini: Indra

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Indra.allCases) { satu in
                ZStack {
                    Circle().fill(satu == kini ? Color(.tinta) : .white.opacity(lewat(satu) ? 1 : 0.6))
                    if lewat(satu) {
                        Image(.ikonCheck)
                            .resizable()
                            .frame(width: 18, height: 18)
                            .foregroundStyle(Color(.diAtasMint))
                    } else {
                        Text(satu.jumlah, format: .number)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(satu == kini ? Color(.diAtasTinta) : Color(.teksKedua))
                    }
                }
                .frame(width: 42, height: 42)
            }
        }
        .animation(.pilih, value: kini)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement()
        .accessibilityLabel("Langkah \(6 - kini.jumlah) dari 5")
    }

    private func lewat(_ satu: Indra) -> Bool { satu.jumlah > kini.jumlah }
}

private struct LingkaranTemuan: View {
    let jumlah: Int
    let temuan: Int
    let ketuk: (Int) -> Void

    var body: some View {
        HStack(spacing: 12) {
            ForEach(1...jumlah, id: \.self) { nomor in
                Button {
                    // Muncul memantul, hilang pelan.
                    withAnimation(nomor == temuan ? .pilih : .titik) { ketuk(nomor) }
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(.lembut))
                            .strokeBorder(Color(.garisPutus), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                        if nomor <= temuan {
                            Circle()
                                .fill(Color(.mintLembut))
                                .overlay {
                                    Image(.ikonCheck)
                                        .resizable()
                                        .frame(width: 22, height: 22)
                                        .foregroundStyle(Color(.diAtasMint))
                                }
                                .transition(.scale(scale: 0.4).combined(with: .opacity))
                        }
                    }
                    .frame(width: 52, height: 52)
                }
                .buttonStyle(.tekan)
                .accessibilityLabel("Temuan \(nomor) dari \(jumlah)")
                .accessibilityAddTraits(nomor <= temuan ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: temuan)
    }
}
