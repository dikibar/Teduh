import SwiftUI
import TeduhAplikasi
import TeduhCore

/// "Aku lagi panik": satu hal setiap layar, dan bantuan orang selalu terjangkau. Urutannya tidak dicatat sebagai momen.
struct AlurPanik: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.openURL) private var bukaAlamat
    let malam: Bool
    let tutup: () -> Void
    let mulai: (Aktivitas) -> Void
    @State private var rute: Rute<Langkah>
    /// Langkah sebelum layar bantuan dibuka, supaya tombol kembali menuju tempat semula.
    @State private var jejak: [Langkah] = []
    @State private var sesi: SesiTemani
    @State private var menelepon = false
    @State private var gagal = false

    enum Langkah: Hashable {
        case awal, rasanya, mendingan, berat, cekBadan, cariBantuan, sebutLima
        case cara(SesiTemani.Cara)
        case orang(OrangTepercaya?)
        case jadiBekal(Bekal)
    }

    init(
        _ awal: Langkah = .awal, sesi: SesiTemani, malam: Bool, tutup: @escaping () -> Void,
        mulai: @escaping (Aktivitas) -> Void
    ) {
        _rute = State(initialValue: Rute(awal))
        _sesi = State(initialValue: sesi)
        self.malam = malam
        self.tutup = tutup
        self.mulai = mulai
    }

    var body: some View {
        ZStack {
            if let pemeran = PemeranPanik(rute.kini) {
                PanggungPanik(pemeran: pemeran, malam: malam).transition(.opacity)
            }
            PanggungAlur(rute: rute) { langkah in layar(langkah) }
        }
        .preference(key: AtasGelap.self, value: malam && PemeranPanik(rute.kini) != nil)
        .lembar($menelepon) {
            LembarHealing(telepon: { telepon(.healing119) }, batal: { menelepon = false })
        }
        .alert("Aplikasi Telepon belum bisa dibuka", isPresented: $gagal) {
            Button("Tutup", role: .cancel) {}
        } message: {
            Text("Tekan 119 dari telepon lain, atau minta tolong orang di dekatmu.")
        }
    }

    @ViewBuilder private func layar(_ langkah: Langkah) -> some View {
        switch langkah {
        case .awal:
            AwalPanikView(
                orang: ruang.orang.first, tutup: tutup, temani: tampilkanCara,
                hubungi: { buka(.orang(ruang.orang.first)) }, bantuan: { buka(.cariBantuan) },
                cekBadan: { buka(.cekBadan) }
            )
            .environment(\.diKartuMalam, malam)
        case .cara(let cara):
            TemaniView(
                cara: cara, tutup: tutup, lanjut: { lakukan(cara) }, ganti: ganti,
                cukup: {
                    sesi.cukup()
                    rute.larut(.rasanya)
                }
            )
            .environment(\.diKartuMalam, malam)
        case .rasanya:
            RasanyaView(
                tutup: tutup, mendingan: { rute.larut(.mendingan) },
                sama: {
                    sesi.ulangi()
                    tampilkanCara()
                }, berat: { rute.larut(.berat) }
            )
            .environment(\.diKartuMalam, malam)
        case .mendingan:
            MendinganView(
                dicoba: sesi.dicoba.last, tutup: tutup,
                simpan: sesi.jadiBekal.map { bekal in { rute.larut(.jadiBekal(bekal)) } }
            )
            .environment(\.diKartuMalam, malam)
        case .berat:
            BeratView(
                orang: ruang.orang.first, tutup: tutup, telepon: { menelepon = true },
                hubungi: { buka(.orang(ruang.orang.first)) }, cekBadan: { buka(.cekBadan) }
            )
            .environment(\.diKartuMalam, malam)
        case .cekBadan:
            CekBadanView(
                kembali: kembali, telepon: { telepon(.darurat) }, orang: { buka(.orang(ruang.orang.first)) },
                temani: {
                    jejak = []
                    sesi.ulangi()
                    tampilkanCara()
                })
        case .cariBantuan:
            CariBantuanView(
                orang: ruang.orang.first, kembali: kembali, healing: { menelepon = true },
                hubungi: { buka(.orang(ruang.orang.first)) }, darurat: { buka(.cekBadan) }, peta: bukaPeta)
        case .orang(let orang):
            AlurOrang(
                awal: orang.map { .hubungi($0, .pesan) } ?? .daftar, tutup: kembali, mulai: mulai)
        case .sebutLima:
            SesiSekitarView(tutup: { _ in rute.larut(.rasanya) }, selesai: { _ in rute.larut(.rasanya) })
        case .jadiBekal(let bekal):
            AlurBekal(.siap(bekal), tutup: tutup, pakai: { _ in tutup() })
        }
    }

    private func tampilkanCara() {
        rute.larut(sesi.kini.map(Langkah.cara) ?? .rasanya)
    }

    private func ganti() {
        sesi.ganti()
        tampilkanCara()
    }

    private func lakukan(_ cara: SesiTemani.Cara) {
        sesi.lanjut()
        guard case .bekal(let bekal) = cara else { return tampilkanCara() }
        switch bekal.aku {
        case .sebutLima: rute.larut(.sebutLima)
        case .kirimPesan(let nama): buka(.orang(ruang.orang.first { $0.nama == nama }), kembaliKe: .rasanya)
        case .minumAir, .lihatBenda, .rasakanLantai, .sendiri: tampilkanCara()
        }
    }

    private func buka(_ langkah: Langkah, kembaliKe asal: Langkah? = nil) {
        jejak.append(asal ?? rute.kini)
        rute.larut(langkah)
    }

    private func kembali() {
        if let sebelumnya = jejak.popLast() { rute.larut(sebelumnya) } else { tutup() }
    }

    private func telepon(_ nomor: NomorBantuan) {
        menelepon = false
        buka(nomor.alamat)
    }

    /// Peta yang mencari dan membaca lokasi, bukan Teduh.
    private func bukaPeta() {
        buka(URL(string: "maps://?q=IGD%20rumah%20sakit"))
    }

    private func buka(_ alamat: URL?) {
        guard let alamat else {
            gagal = true
            return
        }
        bukaAlamat(alamat) { diterima in if !diterima { gagal = true } }
    }
}
