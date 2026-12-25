import SwiftUI
import TeduhCore

extension LamaJeda {
    var nama: LocalizedStringResource {
        switch self {
        case .sampaiBesok: "Sampai besok"
        case .tigaHari: "Selama 3 hari"
        case .satuMinggu: "Selama 1 minggu"
        case .sampaiDinyalakan: "Sampai aku nyalakan lagi"
        }
    }

    var tombol: LocalizedStringResource {
        switch self {
        case .sampaiBesok: "Jeda sampai besok"
        case .tigaHari: "Jeda selama 3 hari"
        case .satuMinggu: "Jeda selama 1 minggu"
        case .sampaiDinyalakan: "Jeda sampai aku nyalakan lagi"
        }
    }
}

extension PengaturanAjakan {
    func keteranganJeda(pada kini: Date) -> Text {
        guard dijeda(pada: kini) else { return Text("Lagi nggak dijeda") }
        return switch jeda {
        case .sampai(let batas):
            Text("Dijeda sampai \(batas, format: .hariTanggal)")
        default: Text("Dijeda sampai kamu nyalakan lagi")
        }
    }
}
