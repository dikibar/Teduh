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
            case .hubungi(let orang): CaraMenghubungiView(orang: orang)
            case .telepon(let orang): TeleponView(orang: orang)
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
    case hubungi(OrangTepercaya)
    case telepon(OrangTepercaya)
    case lokasi(OrangTepercaya)
    case belumTerhubung
}
