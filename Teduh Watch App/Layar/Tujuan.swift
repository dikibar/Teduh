import SwiftUI
import TeduhCore

extension View {
    func tujuanJam() -> some View {
        navigationDestination(for: Tujuan.self) { tujuan in
            switch tujuan {
            case .latihan(let aktivitas): AlurJam(aktivitas: aktivitas)
            case .dariAjakan(let id, let aktivitas): AlurJam(aktivitas: aktivitas, ajakan: id)
            case .jeda: JedaJam()
            case .daftar: DaftarJam()
            case .penanda: PenandaView()
            case .panik: AlurPanikJam()
            case .titip: AlurTitipJam()
            case .daftarBekal: DaftarBekalJam()
            case .bekal(let bekal): PakaiBekalView(bekal: bekal)
            case .hubungi(let orang): CaraMenghubungiView(orang: orang)
            case .telepon(let orang): TeleponView(nama: orang.nama, alamat: orang.alamatTelepon)
            case .healing119: TeleponView(nama: "Healing119", alamat: NomorBantuan.healing119.alamat)
            case .lokasi(let orang): LokasiJam(orang: orang)
            case .belumTerhubung: BelumTerhubungView()
            }
        }
    }
}

enum Tujuan: Hashable {
    case latihan(Aktivitas)
    case dariAjakan(Ajakan.ID, Aktivitas)
    case jeda
    case daftar
    case penanda
    case panik
    case titip
    case daftarBekal
    case bekal(Bekal)
    case hubungi(OrangTepercaya)
    case telepon(OrangTepercaya)
    case healing119
    case lokasi(OrangTepercaya)
    case belumTerhubung
}
