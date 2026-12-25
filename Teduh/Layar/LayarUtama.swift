import SwiftUI
import TeduhAplikasi
import TeduhCore

struct LayarUtama: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(Koneksi.self) private var koneksi
    @Environment(\.scenePhase) private var keadaanAplikasi
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    /// Diperbarui setiap menit dan saat aplikasi dibuka lagi, supaya sapaan dan titipan tidak tertinggal.
    @State private var sekarang = Date.now
    @State private var tab: TabUtama
    @State private var penutup: Penutup?
    /// Tempat yang dituju lewat karakter di Beranda. Tidak mengubah pilihan yang tersimpan.
    @State private var singgah: TempatBeranda?

    /// Hanya satu layar penuh yang terbuka pada satu waktu.
    enum Penutup: Hashable {
        case latihan(Aktivitas, ajakan: Ajakan.ID?)
        case suara(Suara)
        case personalisasi(AlurPersonalisasi.Langkah)
        case ajakan(Ajakan)
        case jurnalTersimpan
        case aturBeranda
    }

    init(tabAwal: TabUtama = .beranda, penutup: Penutup? = nil) {
        _penutup = State(initialValue: penutup)
        _tab = State(initialValue: tabAwal)
    }

    var body: some View {
        ZStack {
            utama
                .accessibilityHidden(penutup != nil)
            // Bukan fullScreenCover, karena perpindahan di Figma melarut, tidak naik dari bawah.
            if let penutup {
                layar(penutup)
                    .id(penutup)
                    .background(Color(.latarTeduh).ignoresSafeArea())
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .animation(kurangiGerak ? .larutSingkat : .larut, value: penutup)
        .preferredColorScheme(atasGelap ? .dark : .light)
        .onChange(of: keadaanAplikasi) { _, baru in
            guard baru == .active else { return }
            sekarang = .now
            singgah = nil
        }
        .task {
            while !Task.isCancelled {
                let detik = 60 - Date.now.timeIntervalSince1970.truncatingRemainder(dividingBy: 60)
                // Dibatalkan berarti layarnya sudah hilang.
                try? await Task.sleep(for: .seconds(detik))
                sekarang = .now
            }
        }
        .onAppear {
            if !ruang.sudahDisambut, penutup == nil { penutup = .personalisasi(.sambutan) }
            terimaUndangan()
        }
        .onChange(of: ruang.undangan) { terimaUndangan() }
        .onChange(of: penutup) { terimaUndangan() }
    }

    private var utama: some View {
        TabView(selection: $tab) {
            Tab(value: TabUtama.beranda) {
                BerandaView(keadaan: keadaan, buka: buka)
                    .toolbarVisibility(.hidden, for: .tabBar)
            }
            Tab(value: TabUtama.latihan) {
                LatihanView(
                    mulai: latih, bukaTitipan: { buka(.titipKhawatir) }, bukaBekal: { latih(.pesanDiri) }
                )
                .toolbarVisibility(.hidden, for: .tabBar)
            }
            Tab(value: TabUtama.tinjauan) {
                TinjauanView(sekarang: sekarang)
                    .toolbarVisibility(.hidden, for: .tabBar)
            }
            Tab(value: TabUtama.profil) {
                ProfilView(
                    lanjutkanPertanyaan: lanjutkanPertanyaan, bukaJurnal: { penutup = .jurnalTersimpan }
                )
                .toolbarVisibility(.hidden, for: .tabBar)
            }
        }
        .bilahTab(BilahTab(terpilih: $tab, malam: tab == .beranda && keadaan.malam))
        .background(Color(.latarTeduh))
    }

    private var keadaan: KeadaanBeranda {
        let jam = Calendar.teduh.component(.hour, from: sekarang)
        return KeadaanBeranda(
            isi: IsiBeranda(
                singgah: singgah, titipan: ruang.titipan, bekal: ruang.bekal,
                jawabanLengkap: ruang.jawaban.lengkap,
                tempat: ruang.pengaturanBeranda.tempat(saran: ruang.saran), pada: sekarang),
            waktu: ruang.pengaturanBeranda.waktu(padaJam: jam), salam: Salam(jam: jam),
            luring: !koneksi.tersambung)
    }

    /// Bilah status putih hanya di atas adegan yang bagian atasnya gelap.
    private var atasGelap: Bool { penutup == nil && tab == .beranda && !keadaan.adegan.atasTerang }

    @ViewBuilder private func layar(_ satu: Penutup) -> some View {
        switch satu {
        case .latihan(let aktivitas, let ajakan):
            AlurLatihan(
                .latihan(aktivitas), ajakan: ajakan, tutup: tutup, pilihLain: pilihLain,
                panik: { buka(.panik) })
        case .suara(let suara):
            AlurLatihan(
                .latihan(.suaraTenang), suara: suara, tutup: tutup, pilihLain: pilihLain,
                panik: { buka(.panik) })
        case .personalisasi(let awal):
            AlurPersonalisasi(awal: awal, tutup: tutup, mulai: latih, pilihLain: pilihLain)
        case .jurnalTersimpan:
            JurnalTersimpanView(tutup: tutup, tulis: { latih(.jurnal) })
        case .ajakan(let ajakan):
            KenapaDiajakView(
                ajakan: ajakan, tutup: tutup, mulai: { penutup = .latihan($0, ajakan: ajakan.id) },
                pilihLain: pilihLain)
        case .aturBeranda:
            AturBerandaView(awal: ruang.pengaturanBeranda) {
                singgah = nil
                tutup()
            }
        }
    }

    private func tutup() { penutup = nil }
    private func latih(_ aktivitas: Aktivitas) { penutup = .latihan(aktivitas, ajakan: nil) }

    private func buka(_ tujuan: TujuanBeranda) {
        switch tujuan {
        case .latihan(let aktivitas): latih(aktivitas)
        case .suara(let suara): penutup = .suara(suara)
        case .menulis: latih(.jurnal)
        case .pilihLain: pilihLain()
        case .pertanyaan: lanjutkanPertanyaan()
        case .atur: penutup = .aturBeranda
        case .panik: latih(.amatiSekitar)
        case .singgah(let tempat): singgah = tempat
        case .titipKhawatir, .bukaTitipan: latih(.jurnal)
        case .titipanBesok:
            for satu in ruang.titipan.bisaDibuka(pada: sekarang) {
                ruang.simpan(satu.dipindahKeBesok(pada: sekarang))
            }
        case .bekal(let satu): latih(satu.aku.aktivitas ?? .amatiSekitar)
        }
    }

    private func pilihLain() {
        penutup = nil
        withAnimation(kurangiGerak ? nil : .penandaTab) { tab = .latihan }
    }

    private func lanjutkanPertanyaan() {
        penutup = .personalisasi(.tanya(ruang.jawaban.pertanyaanBerikutnya ?? .situasi))
    }

    /// Latihan yang sedang berjalan tidak disela; undangannya menunggu sampai layar itu ditutup.
    private func terimaUndangan() {
        guard let undangan = ruang.undangan else { return }
        switch penutup {
        case .latihan, .suara, .personalisasi: return
        case .ajakan, .jurnalTersimpan, .aturBeranda, nil: break
        }
        ruang.tutupUndangan()
        switch undangan {
        case .detak(let ajakan): penutup = .ajakan(ajakan)
        case .jamPilihan:
            tutup()
            tab = .beranda
        case .bekal(let satu): buka(.bekal(satu))
        }
    }
}
