import SwiftUI
import TeduhCore

struct SesiOtotView: View {
    let tutup: (HasilSesi?) -> Void
    let selesai: (HasilSesi) -> Void
    @State private var sesi = SesiOtot(mulai: .now)
    @State private var mulai = Date.now
    @State private var panduan = PanduanSuara()

    var body: some View {
        LayarSesi(judul: "Relaksasi otot", warna: Color(.langitOtot), tutup: { tutup(hasil(.terputus)) }) {
            TombolPanduanSuara(panduan: panduan)
        } isi: {
            Spacer(minLength: 16)
            TokohOtot(sesi: sesi)
            Spacer(minLength: 24)
            TimelineView(.periodic(from: .now, by: 0.25)) { konteks in
                if let titik = sesi.titik(pada: konteks.date) {
                    IsiOtot(titik: titik, dijeda: sesi.dijeda, panduan: panduan)
                }
            }
        } bawah: {
            Text("Buat tegang sehari-hari. Ada yang sakit? Lewati saja.")
                .gayaKeterangan()
                .multilineTextAlignment(.center)
            KendaliJeda(dijeda: sesi.dijeda, judulLain: "Lewati", ubah: ubahJeda) {
                sesi.lewatiBagian(pada: .now)
                if sesi.titik(pada: .now) == nil { selesai(hasil(.terputus)) }
            }
        }
        .task(id: sesi) { await tungguHabis() }
        .menjagaSesi(berjalan: !sesi.dijeda) { sesi.jeda(pada: .now) }
        .onDisappear { panduan.diam() }
    }

    private func ubahJeda() {
        sesi.dijeda ? sesi.lanjut(pada: .now) : sesi.jeda(pada: .now)
    }

    private func hasil(_ status: StatusSesi) -> HasilSesi {
        HasilSesi(mulai: mulai, durasi: sesi.terpakai(pada: .now), status: status)
    }

    private func tungguHabis() async {
        guard !sesi.dijeda, sesi.sisa(pada: .now) > 0,
            await WaktuSesi.sampaiHabis({ sesi.sisa(pada: .now) })
        else { return }
        selesai(hasil(.selesai))
    }
}

/// Mengangkat tangan selama tegang dan menurunkannya saat lemas, mengikuti jam sesi.
private struct TokohOtot: View {
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    /// Lama tangan bergerak di awal setiap fase.
    private static let lamaGerak = 0.8
    let sesi: SesiOtot

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: sesi.dijeda)) { konteks in
            PanggungTokoh(tokoh: .otot, cara: cara(pada: konteks.date), lebar: 216)
        }
    }

    private func cara(pada waktu: Date) -> GambarGerak.Cara {
        guard let titik = sesi.titik(pada: waktu) else { return .diam }
        let tegang = titik.fase == .tegang
        let berjalan = (tegang ? SesiOtot.lamaTegang : SesiOtot.lamaLemas) - titik.sisa
        let maju = kurangiGerak ? 1 : min(1, berjalan / Self.lamaGerak)
        let halus = maju * maju * (3 - 2 * maju)
        return .pose(dari: tegang ? 0 : 1, ke: tegang ? 1 : 0, bagian: halus)
    }
}

private struct IsiOtot: View {
    let titik: SesiOtot.Titik
    let dijeda: Bool
    let panduan: PanduanSuara

    private var arahan: LocalizedStringResource {
        titik.fase == .tegang ? titik.bagian.arahanTegang : titik.bagian.arahanLemas
    }

    var body: some View {
        VStack(spacing: 8) {
            PenunjukWaktu(judul: dijeda ? "Lagi dijeda" : arahan, sisa: titik.sisa)
            HStack(spacing: 8) {
                pil("Tegangkan", aktif: titik.fase == .tegang)
                pil(titik.fase == .tegang ? "Lalu lemaskan" : "Lemaskan", aktif: titik.fase == .lemas)
            }
            UrutanBagian(kini: titik.bagian).padding(.top, 16)
        }
        .padding(.horizontal, 20)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: titik.fase) { _, _ in !dijeda }
        .onChange(of: titik.fase, initial: true) { _, _ in ucapkan() }
        .onChange(of: titik.bagian) { _, _ in ucapkan() }
    }

    private func ucapkan() {
        if !dijeda { panduan.ucapkan(arahan) }
    }

    private func pil(_ judul: LocalizedStringKey, aktif: Bool) -> some View {
        Text(judul)
            .font(.subheadline)
            .foregroundStyle(aktif ? Color(.diAtasTinta) : Color(.diAtasAprikot))
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background(aktif ? Color(.tinta) : Color(.aprikot), in: .rect(cornerRadius: 17))
            .animation(.pilih, value: aktif)
            .accessibilityHidden(true)
    }
}

private struct UrutanBagian: View {
    let kini: BagianTubuh

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(BagianTubuh.allCases) { satu in
                VStack(spacing: 8) {
                    Capsule()
                        .fill(satu.rawValue <= kini.rawValue ? Color(.violet) : Color(.aprikot))
                        .frame(maxWidth: 46)
                        .frame(height: 6)
                    Text(satu.nama)
                        .font(.footnote.weight(satu == kini ? .semibold : .medium))
                        .foregroundStyle(satu == kini ? Color(.teksUtama) : Color(.teksKedua))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(16)
        .kartu()
        .animation(.geser, value: kini)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement()
        .accessibilityLabel("Bagian \(kini.rawValue + 1) dari 5, \(String(localized: kini.nama))")
    }
}

extension BagianTubuh {
    fileprivate var nama: LocalizedStringResource {
        switch self {
        case .tangan: "Tangan"
        case .bahu: "Bahu"
        case .wajah: "Wajah"
        case .perut: "Perut"
        case .kaki: "Kaki"
        }
    }

    fileprivate var arahanTegang: LocalizedStringResource {
        switch self {
        case .tangan: "Kepalkan kedua tangan"
        case .bahu: "Angkat bahu ke telinga"
        case .wajah: "Kerutkan wajahmu"
        case .perut: "Kencangkan perutmu"
        case .kaki: "Tekuk jari-jari kakimu"
        }
    }

    fileprivate var arahanLemas: LocalizedStringResource {
        switch self {
        case .tangan: "Lepaskan pelan-pelan"
        case .bahu: "Turunkan pelan-pelan"
        case .wajah: "Lemaskan wajahmu"
        case .perut: "Lepaskan pelan-pelan"
        case .kaki: "Luruskan lagi"
        }
    }
}
