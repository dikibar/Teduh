import SwiftUI
import TeduhCore

/// Mengamati sekitar 5-4-3-2-1, tanpa batas waktu.
struct SesiSekitarView: View {
    let tutup: (HasilSesi?) -> Void
    let selesai: (HasilSesi) -> Void
    @State private var sesi = SesiSekitar()
    @State private var jam = PenghitungSesi(durasi: 3600, mulai: .now)
    @State private var mulai = Date.now
    @State private var panduan = PanduanSuara()

    var body: some View {
        LayarSesi(judul: "Amati sekitar", warna: Color(.mintLembut), tutup: { tutup(hasil(.terputus)) }) {
            TombolPanduanSuara(panduan: panduan)
        } isi: {
            KemajuanIndra(kini: sesi.indra).padding(.top, 8)
            Spacer(minLength: 16)
            PanggungTokoh(tokoh: .tokohSekitar, lebar: 200)
            Spacer(minLength: 24)
            VStack(spacing: 8) {
                Text(sesi.indra.arahan)
                    .font(.title.bold())
                    .foregroundStyle(Color(.teksUtama))
                    .accessibilityAddTraits(.isHeader)
                Text(sesi.indra.rincian)
                    .font(.callout)
                    .foregroundStyle(Color(.teksKedua))
                LingkaranTemuan(jumlah: sesi.indra.jumlah, temuan: sesi.temuan) { sesi.ketuk($0) }
                    .padding(.top, 14)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 28)
            .padding(.bottom, 12)
        } bawah: {
            VStack(spacing: 4) {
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
        ubah(&sesi)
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
                    Circle().fill(
                        satu == kini ? Color(.tinta) : Color(.garisKartu).opacity(lewat(satu) ? 1 : 0.6))
                    if lewat(satu) {
                        Image(.ikonCheck)
                            .resizable()
                            .frame(width: 18, height: 18)
                            .foregroundStyle(Color(.diAtasMint))
                    } else {
                        Text(satu.jumlah, format: .number)
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(satu == kini ? Color(.diAtasTinta) : Color(.teksKedua))
                    }
                }
                .frame(width: 42, height: 42)
            }
        }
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
                    ketuk(nomor)
                } label: {
                    ZStack {
                        if nomor <= temuan {
                            Circle().fill(Color(.mintLembut))
                            Image(.ikonCheck)
                                .resizable()
                                .frame(width: 22, height: 22)
                                .foregroundStyle(Color(.diAtasMint))
                        } else {
                            Circle()
                                .fill(Color(.lembut))
                                .strokeBorder(
                                    Color(.garisPutus), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                        }
                    }
                    .frame(width: 52, height: 52)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Temuan \(nomor) dari \(jumlah)")
                .accessibilityAddTraits(nomor <= temuan ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: temuan)
    }
}
