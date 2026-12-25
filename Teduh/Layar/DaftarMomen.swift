import SwiftUI
import TeduhCore

struct DaftarMomen: View {
    let momen: [Momen]

    var body: some View {
        VStack(spacing: 10) {
            ForEach(momen) { satu in
                NavigationLink(value: satu) {
                    BarisLencana(
                        gambar: satu.sesi?.aktivitas.ikon ?? .ikonPin,
                        gaya: satu.sesi?.aktivitas.gayaLencana ?? .lembut,
                        judul: Text(satu.waktu.jam(di: satu.zonaWaktu)), keterangan: keterangan(satu)
                    ) { Panah() }
                    .accessibilityElement(children: .combine)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func keterangan(_ satu: Momen) -> Text {
        guard let sesi = satu.sesi else { return Text("Ditandai saja") }
        if sesi.status == .terputus { return Text("\(Text(sesi.aktivitas.nama)), berhenti lebih awal") }
        guard let respons = sesi.respons, respons != .dilewati else { return Text(sesi.aktivitas.nama) }
        return Text("\(Text(sesi.aktivitas.nama)), \(Text(respons.nama))")
    }
}
