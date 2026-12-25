import SwiftUI
import TeduhAplikasi
import TeduhCore

extension Aktivitas {
    @MainActor
    func keterangan(_ ruang: RuangTeduh) -> Text {
        switch self {
        case .amatiSekitar: Text("\(SesiSekitar.menit) menit")
        case .aturNapas: Text("\(ruang.pengaturanNapas.menit) menit")
        case .getaranTenang: Text("Di Apple Watch")
        case .relaksasiOtot: Text("\(Int(SesiOtot.durasi / 60)) menit")
        case .suaraTenang: Text("Selama yang kamu mau")
        case .pesanDiri:
            ruang.pesan.isEmpty ? Text("Tulis pesan pertamamu") : Text("\(ruang.pesan.count) pesan")
        case .orangTepercaya:
            ruang.orang.isEmpty ? Text("Hubungi saat perlu") : Text("\(ruang.orang.count) orang")
        case .jurnal: Text("Ditemani pertanyaan")
        }
    }
}
