import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Menitip khawatir ke stoples, lalu membukanya lagi di jam yang dipilih. Isinya dihapus begitu selesai dibahas.
struct AlurTitip: View {
    @Environment(RuangTeduh.self) private var ruang
    let tutup: () -> Void
    let mulai: (Aktivitas) -> Void
    private let awal: Langkah
    @State private var rute: Rute<Langkah>
    @State private var draf: DrafTitipan
    /// Terisi selama stoples dibuka.
    @State private var sesi: SesiStoples?

    enum Awal: Hashable {
        case awal
        case tulis(String)
        case buka
        case daftar
    }

    enum Langkah: Hashable {
        case awal, tulis, jam, muncul, daftar
        case sudah([Titipan], bisaDiambil: Bool)
        case buka, tutupStoples
        case pilah(Titipan)
        case langkahKecil(Titipan)
        case orang(Titipan)
        case terlewat([Titipan])
        case hapus([Titipan], dari: AsalHapus)
    }

    enum AsalHapus: Hashable { case daftar, terlewat }

    init(
        _ awal: Awal = .awal, titipan: [Titipan], pada kini: Date = .now, tutup: @escaping () -> Void,
        mulai: @escaping (Aktivitas) -> Void
    ) {
        var isi = ""
        var sesi: SesiStoples?
        let langkah: Langkah
        switch awal {
        case .awal: langkah = .awal
        case .daftar: langkah = .daftar
        case .tulis(let teks):
            isi = String(teks.prefix(Titipan.panjangMaksimum))
            langkah = .tulis
        case .buka:
            let siap = titipan.bisaDibuka(pada: kini)
            if siap.isEmpty {
                langkah = .awal
            } else if siap.allSatisfy({ $0.keadaan(pada: kini) == .terlewat }) {
                langkah = .terlewat(siap)
            } else {
                sesi = SesiStoples(titipan, pada: kini)
                langkah = .buka
            }
        }
        self.awal = langkah
        _rute = State(initialValue: Rute(langkah))
        _draf = State(initialValue: DrafTitipan(isi: isi, pada: kini))
        _sesi = State(initialValue: sesi)
        self.tutup = tutup
        self.mulai = mulai
    }

    var body: some View {
        PanggungAlur(rute: rute) { langkah in layar(langkah) }
            .task(id: sesi?.batas) { await tutupSaatHabis() }
    }

    @ViewBuilder private func layar(_ langkah: Langkah) -> some View {
        switch langkah {
        case .awal:
            AwalTitipView(
                adaTitipan: !ruang.titipan.isEmpty, tutup: tutup, titip: mulaiMenulis,
                lihat: { rute.maju(.daftar) })
        case .tulis:
            TulisTitipanView(
                isi: $draf.isi, kembali: { mundur(dari: .tulis, ke: .awal) }, lanjut: { rute.maju(.jam) })
        case .jam:
            PilihJamView(draf: $draf, kembali: { rute.mundur(.tulis) }, lanjut: { rute.maju(.muncul) })
        case .muncul:
            SaatMunculView(draf: $draf, kembali: { rute.mundur(.jam) }, masukkan: masukkan)
        case .sudah(let titipan, let bisaDiambil):
            SudahDititipView(
                titipan: titipan, tutup: tutup, ambilLagi: bisaDiambil ? { ambilLagi(titipan) } : nil)
        case .daftar:
            DaftarTitipanView(
                titipan: ruang.titipan, kembali: { mundur(dari: .daftar, ke: .awal) }, tambah: mulaiMenulis,
                pilih: { rute.maju(.hapus([$0], dari: .daftar)) })
        case .buka:
            if let sesi {
                BukaTitipanView(
                    sesi: sesi, tutup: { rute.maju(.tutupStoples) }, masih: { rute.maju(.pilah($0)) },
                    sudahNggak: { selesaikan($0, .sudahNggak) })
            }
        case .pilah(let titipan):
            if let sesi {
                PilahTitipanView(
                    titipan: titipan, sesi: sesi, kembali: { rute.mundur(.buka) },
                    langkahKecil: { rute.maju(.langkahKecil(titipan)) },
                    dibiarkan: { selesaikan(titipan, .dibiarkan) },
                    besok: { selesaikan(titipan, .dititipLagi) }, cerita: { rute.maju(.orang(titipan)) })
            }
        case .langkahKecil(let titipan):
            LangkahKecilTitipanView(
                soal: titipan.isi, kembali: { rute.mundur(.pilah(titipan)) },
                selesai: { selesaikan(titipan, .langkah($0)) })
        case .orang(let titipan):
            AlurOrang(awal: .daftar, tutup: { rute.mundur(.pilah(titipan)) }, mulai: mulai)
        case .tutupStoples:
            TutupStoplesView(
                langkah: sesi?.langkah, tutup: tutup,
                titipSisanya: sesi.flatMap { sesi in
                    sesi.tersisa.isEmpty ? nil : { pindahkanKeBesok(sesi.tersisa) }
                })
        case .terlewat(let titipan):
            TerlewatView(
                titipan: titipan, tutup: tutup, buka: bukaSekarang, pindah: { pindahkanKeBesok(titipan) },
                hapus: { rute.maju(.hapus(titipan, dari: .terlewat)) })
        case .hapus(let titipan, let asal):
            HapusTitipanView(
                jumlah: titipan.count, tutup: tutup, hapus: { hapus(titipan) },
                batal: { rute.mundur(asal == .daftar ? .daftar : .terlewat(titipan)) })
        }
    }

    private func mundur(dari langkah: Langkah, ke sebelumnya: Langkah) {
        if awal == langkah { tutup() } else { rute.mundur(sebelumnya) }
    }

    private func mulaiMenulis() {
        draf = DrafTitipan(pada: .now)
        rute.maju(.tulis)
    }

    private func masukkan() {
        guard let titipan = draf.titipan(pada: .now) else { return }
        ruang.simpan(titipan)
        rute.maju(.sudah([titipan], bisaDiambil: true))
    }

    /// Tulisannya masih ada di draf, jadi bisa langsung diubah.
    private func ambilLagi(_ titipan: [Titipan]) {
        titipan.forEach(ruang.hapus)
        rute.mundur(.tulis)
    }

    private func bukaSekarang() {
        sesi = SesiStoples(ruang.titipan, pada: .now)
        rute.mundur(sesi == nil ? .awal : .buka)
    }

    private func pindahkanKeBesok(_ titipan: [Titipan]) {
        let pindahan = titipan.map { $0.dipindahKeBesok(pada: .now) }
        pindahan.forEach(ruang.simpan)
        rute.mundur(.sudah(pindahan, bisaDiambil: false))
    }

    private func hapus(_ titipan: [Titipan]) {
        titipan.forEach(ruang.hapus)
        rute.mundur(ruang.titipan.isEmpty ? .awal : .daftar)
    }

    private func selesaikan(_ titipan: Titipan, _ hasil: SesiStoples.Hasil) {
        switch hasil {
        case .sudahNggak, .dibiarkan, .langkah: ruang.hapus(titipan)
        case .dititipLagi: ruang.simpan(titipan.dipindahKeBesok(pada: .now))
        }
        withAnimation(.geser) { sesi?.tandai(titipan.id, hasil) }
        let habis = sesi.map { $0.kini == nil || $0.batas <= .now } ?? true
        if habis {
            rute.maju(.tutupStoples)
        } else if rute.kini != .buka {
            rute.mundur(.buka)
        }
    }

    /// Orang yang sedang menulis langkah kecil atau menghubungi seseorang tidak disela.
    private func tutupSaatHabis() async {
        guard let batas = sesi?.batas else { return }
        // Dibatalkan berarti stoplesnya sudah ditutup.
        guard (try? await Task.sleep(for: .seconds(max(0, batas.timeIntervalSinceNow)))) != nil else {
            return
        }
        switch rute.kini {
        case .buka, .pilah: rute.maju(.tutupStoples)
        default: break
        }
    }
}

/// Titipan yang sedang ditulis. Hanya di memori sampai masuk ke stoples.
struct DrafTitipan: Hashable {
    enum Jam: Hashable {
        case usulan(WaktuBuka)
        case sendiri
    }

    enum Muncul: Hashable { case bilangNanti, halKecil, sebutLima, sendiri }

    var isi: String
    var jam: Jam
    var jamSendiri: Date
    var menit = Titipan.menitAwal
    var muncul = Muncul.bilangNanti
    var tulisanMuncul = ""

    init(isi: String = "", pada kini: Date) {
        self.isi = isi
        let usulan = WaktuBuka.allCases.first { $0.tanggal(dari: kini) != nil }
        jam = usulan.map(Jam.usulan) ?? .sendiri
        jamSendiri = kini.addingTimeInterval(60 * 60)
    }

    func buka(pada kini: Date) -> Date {
        switch jam {
        case .usulan(let waktu): waktu.tanggal(dari: kini) ?? jamSendiri
        case .sendiri: jamSendiri
        }
    }

    /// `nil` selama tulisan sendirinya masih kosong.
    var saatMuncul: Titipan.SaatMuncul? {
        switch muncul {
        case .bilangNanti: .bilangNanti
        case .halKecil: .halKecil
        case .sebutLima: .sebutLima
        case .sendiri: Bekal.rapikan(tulisanMuncul).map(Titipan.SaatMuncul.sendiri)
        }
    }

    func titipan(pada kini: Date) -> Titipan? {
        saatMuncul.flatMap {
            Titipan(isi: isi, dibuat: kini, buka: buka(pada: kini), menit: menit, saatMuncul: $0)
        }
    }
}
