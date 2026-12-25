import SwiftUI
import TeduhCore
import UserNotifications
import WatchKit

@main
struct TeduhWatchApp: App {
    @WKApplicationDelegateAdaptor(PeluncurJam.self) private var peluncur

    var body: some Scene {
        WindowGroup {
            #if DEBUG
                if let layar = UserDefaults.standard.string(forKey: "layar") {
                    LayarContoh(layar: layar)
                } else {
                    AkarJam()
                }
            #else
                AkarJam()
            #endif
        }
        WKNotificationScene(controller: PengendaliAjakan.self, category: "ajakan")
    }
}

/// Satu untuk seluruh umur aplikasi, supaya ajakan yang dibuka saat peluncuran tidak hilang.
@MainActor
enum IntiJam {
    static let ruang = RuangJam()
}

private struct AkarJam: View {
    var body: some View {
        MenuView().environment(IntiJam.ruang)
    }
}

final class PeluncurJam: NSObject, WKApplicationDelegate, UNUserNotificationCenterDelegate {
    /// Penerima notifikasi harus terpasang sebelum peluncuran selesai.
    func applicationDidFinishLaunching() { UNUserNotificationCenter.current().delegate = self }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
        withCompletionHandler selesai: @escaping () -> Void
    ) {
        let id = (response.notification.request.content.userInfo["ajakan"] as? String).flatMap(UUID.init)
        let dibuka = response.actionIdentifier != UNNotificationDismissActionIdentifier
        nonisolated(unsafe) let selesai = selesai
        Task { @MainActor in
            if let id, dibuka { IntiJam.ruang.bukaAjakan(id) }
            selesai()
        }
    }
}

#if DEBUG
    /// Membuka satu layar langsung dengan data contoh: `-layar aturNapas`.
    struct LayarContoh: View {
        let layar: String
        @State private var ruang: RuangJam

        init(layar: String) {
            self.layar = layar
            _ruang = State(
                initialValue: RuangJam(contoh: Self.kiriman(layar), ponselTerjangkau: layar != "tanpaPonsel"))
        }

        private static func kiriman(_ layar: String) -> KirimanKeJam {
            KirimanKeJam(
                pesan: [
                    "Kamu pernah melewati ini. Pelan-pelan saja, satu hal dulu.",
                    "Minum air, lalu duduk sebentar.",
                ]
                .compactMap { PesanDiri(teks: $0, dibuat: .now) },
                saran: layar == "tanpaPonsel" ? [] : [.amatiSekitar, .getaranTenang], ajakan: ajakan(),
                orang: orang)
        }

        private static func ajakan(
            umur: TimeInterval = 120, pola: PolaPribadi? = PolaPribadi(bawah: 68, atas: 80),
            aktivitas: Aktivitas = .amatiSekitar
        ) -> Ajakan {
            let ukur = Date.now.addingTimeInterval(-umur)
            return Ajakan(waktu: ukur, waktuUkur: ukur, bpm: 92, pola: pola, aktivitas: aktivitas)
        }

        /// Nomor fiktif.
        static let orang = [
            OrangTepercaya(nama: "Rani", hubungan: "Kakak", nomor: "+62 555 0101"),
            OrangTepercaya(nama: "Dimas", hubungan: "Teman dekat", nomor: "+62 555 0102"),
            OrangTepercaya(nama: "Ibu", hubungan: "Keluarga", nomor: "+62 555 0103"),
        ].compactMap { $0 }

        var body: some View {
            Group {
                if let aktivitas = Aktivitas(rawValue: layar) {
                    NavigationStack { AlurJam(aktivitas: aktivitas).tujuanJam() }
                } else {
                    switch layar {
                    case "tanggapan": NavigationStack { TanggapanJam { _ in } }
                    case "penanda": NavigationStack { PenandaView() }
                    case "ajakan": NotifikasiAjakan()
                    case "kenapa": kenapa(Self.ajakan())
                    case "kenapaJurnal": kenapa(Self.ajakan(aktivitas: .jurnal))
                    case "kenapaTerdahulu": kenapa(Self.ajakan(umur: 9000))
                    case "kenapaTanpaPola": kenapa(Self.ajakan(pola: nil))
                    case "waktuAjakan": NavigationStack { WaktuAjakanView { _ in } }
                    case "jeda": NavigationStack { JedaJam() }
                    case "hubungi": NavigationStack { CaraMenghubungiView(orang: Self.orang[0]).tujuanJam() }
                    case "telepon": NavigationStack { TeleponView(orang: Self.orang[0]) }
                    case "lokasi": NavigationStack { LokasiJam(orang: Self.orang[0]) }
                    case "cekPesan": NavigationStack { CekPesanView(orang: Self.orang[0]) }
                    case "belumTerhubung": NavigationStack { BelumTerhubungView() }
                    case "pilih": NavigationStack { DaftarJam() }
                    default: MenuView()
                    }
                }
            }
            .environment(ruang)
        }

        private func kenapa(_ ajakan: Ajakan) -> some View {
            NavigationStack { KenapaView(ajakan: ajakan).tujuanJam() }
        }
    }
#endif
