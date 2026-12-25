import SwiftUI
import TeduhAplikasi
import TeduhCore

struct LayarUtama: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(LayananAjakan.self) private var layanan
    @Environment(Koneksi.self) private var koneksi
    @Environment(\.scenePhase) private var keadaanAplikasi
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    /// Diperbarui setiap menit dan saat aplikasi dibuka lagi, supaya sapaan dan titipan tidak tertinggal.
    @State private var sekarang = Date.now
    @State private var tab: TabUtama
    @State private var terbuka: Bukaan?
    /// Halaman dalam yang sedang terbuka di tiap tab.
    @State private var jalurTinjauan = NavigationPath()
    @State private var jalurProfil: [TujuanProfil] = []
    /// Tempat yang dituju lewat karakter di Beranda. Tidak mengubah pilihan yang tersimpan.
    @State private var singgah: TempatBeranda?
    /// Dilaporkan layar penuh yang sedang terbuka.
    @State private var penutupGelap = false

    /// Hanya satu layar penuh yang terbuka pada satu waktu.
    enum Penutup: Hashable {
        case latihan(Aktivitas, ajakan: Ajakan.ID?)
        case suara(Suara)
        case personalisasi(AlurPersonalisasi.Langkah)
        case ajakan(Ajakan)
        /// Dari notifikasi di jam yang dipilih pengguna.
        case jedaSebentar
        case aturAjakan
        case jurnalTersimpan
        case aturBeranda
        /// Terisi bila satu bekal yang dipakai, bukan urutan dari awal.
        case panik(Bekal?)
        case bantuan
        case titip(AlurTitip.Awal)
        case bekal
    }

    /// Satu kali membuka layar penuh. Tanda baru setiap kali, supaya layar yang dibuka lagi saat masih memudar
    /// tidak meneruskan isi lamanya.
    private struct Bukaan {
        let tanda = UUID()
        let isi: Penutup
    }

    private var penutup: Penutup? {
        get { terbuka?.isi }
        nonmutating set { terbuka = newValue.map(Bukaan.init) }
    }

    init(tabAwal: TabUtama = .beranda, penutup: Penutup? = nil) {
        _terbuka = State(initialValue: penutup.map(Bukaan.init))
        _tab = State(initialValue: tabAwal)
    }

    var body: some View {
        ZStack {
            utama
                .accessibilityHidden(penutup != nil)
            // Bukan fullScreenCover, karena perpindahan di Figma melarut, tidak naik dari bawah.
            if let terbuka {
                layar(terbuka.isi)
                    .id(terbuka.tanda)
                    .background(Color(.latarTeduh).ignoresSafeArea())
                    .transition(LarutTanpaSentuhan())
                    .zIndex(1)
            }
        }
        .onPreferenceChange(AtasGelap.self) { gelap in penutupGelap = gelap }
        .animation(kurangiGerak ? .larutSingkat : .larut, value: terbuka?.tanda)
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
                    mulai: latih, bukaTitipan: { buka(.titipKhawatir) }, bukaBekal: { penutup = .bekal }
                )
                .toolbarVisibility(.hidden, for: .tabBar)
            }
            Tab(value: TabUtama.tinjauan) {
                TinjauanView(sekarang: sekarang, jalur: $jalurTinjauan)
                    .toolbarVisibility(.hidden, for: .tabBar)
            }
            Tab(value: TabUtama.profil) {
                ProfilView(
                    jalur: $jalurProfil,
                    lanjutkanPertanyaan: lanjutkanPertanyaan, bukaJurnal: { penutup = .jurnalTersimpan },
                    cariBantuan: { penutup = .bantuan }, aturAjakan: { penutup = .aturAjakan }
                )
                .toolbarVisibility(.hidden, for: .tabBar)
            }
        }
        .bilahTab(
            BilahTab(terpilih: $tab, malam: tab == .beranda && keadaan.malam), tampil: !diHalamanDalam
        )
        .background(Color(.latarTeduh))
    }

    private var diHalamanDalam: Bool {
        switch tab {
        case .beranda, .latihan: false
        case .tinjauan: !jalurTinjauan.isEmpty
        case .profil: !jalurProfil.isEmpty
        }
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
    private var atasGelap: Bool {
        penutup == nil ? tab == .beranda && !keadaan.adegan.atasTerang : penutupGelap
    }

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
            AlurJurnalTersimpan(tutup: tutup, tulis: { latih(.jurnal) }, mulai: latih)
        case .ajakan(let ajakan):
            KenapaDiajakView(
                ajakan: ajakan, tutup: tutup, mulai: { penutup = .latihan($0, ajakan: ajakan.id) },
                pilihLain: pilihLain, matikan: matikanAjakanDetak)
        case .jedaSebentar:
            JedaSebentarView(
                aktivitas: ruang.saranDiPonsel, jam: ruang.pengaturanAjakan.jamPilihan, waktu: keadaan.waktu,
                tutup: tutup, mulai: latih, pilihLain: pilihLain)
        case .aturAjakan:
            AlurAjakan(
                pengaturan: ruang.pengaturanAjakan, tutup: tutup, lanjutkanPertanyaan: lanjutkanPertanyaan)
        case .aturBeranda:
            AturBerandaView(awal: ruang.pengaturanBeranda) {
                singgah = nil
                tutup()
            }
        case .panik(let bekal):
            let sesi = bekal.map(SesiTemani.init(mulaiDari:)) ?? SesiTemani(bekal: ruang.bekal)
            AlurPanik(
                bekal.map { .cara(.bekal($0)) } ?? .awal, sesi: sesi, malam: keadaan.waktu == .malam,
                tutup: tutup, mulai: latih)
        case .bantuan:
            AlurPanik(
                .cariBantuan, sesi: SesiTemani(bekal: ruang.bekal), malam: keadaan.waktu == .malam,
                tutup: tutup, mulai: latih)
        case .titip(let awal):
            AlurTitip(awal, titipan: ruang.titipan, tutup: tutup, mulai: latih)
        case .bekal:
            AlurBekal(tutup: tutup, pakai: pakai)
        }
    }

    /// Bekal yang punya latihan langsung memulainya; yang lain ditemani di bukit.
    private func pakai(_ bekal: Bekal) {
        if let aktivitas = bekal.aku.aktivitas { latih(aktivitas) } else { penutup = .panik(bekal) }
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
        case .panik: penutup = .panik(nil)
        case .singgah(let tempat): singgah = tempat
        case .titipKhawatir: penutup = .titip(.awal)
        case .bukaTitipan: penutup = .titip(.buka)
        case .titipanBesok:
            for satu in ruang.titipan.bisaDibuka(pada: sekarang) {
                ruang.simpan(satu.dipindahKeBesok(pada: sekarang))
            }
        case .bekal(let satu): pakai(satu)
        }
    }

    /// Berhasil atau tidak, layar pengaturannya memperlihatkan keadaan yang sebenarnya.
    private func matikanAjakanDetak() {
        Task {
            await layanan.ubahAjakanDetak(false)
            penutup = .aturAjakan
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
        case .latihan, .suara, .personalisasi, .panik, .bantuan, .titip, .bekal, .aturAjakan: return
        case .ajakan, .jedaSebentar, .jurnalTersimpan, .aturBeranda, nil: break
        }
        ruang.tutupUndangan()
        switch undangan {
        case .detak(let ajakan): penutup = .ajakan(ajakan)
        case .jamPilihan: penutup = .jedaSebentar
        case .bekal(let satu): buka(.bekal(satu))
        }
    }
}

/// Layar yang sedang memudar tidak menangkap ketukan untuk layar di bawahnya.
private struct LarutTanpaSentuhan: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .opacity(phase.isIdentity ? 1 : 0)
            .allowsHitTesting(phase.isIdentity)
    }
}
