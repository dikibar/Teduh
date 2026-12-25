import Charts
import SwiftUI
import TeduhCore

struct RiwayatAjakan: View {
    let ajakan: [Ajakan]
    let tanpa: [HariTanpaAjakan]
    /// Angka lama ikut hilang saat data detak dimatikan.
    let denganAngka: Bool

    private enum Baris: Identifiable {
        case ajakan(Ajakan)
        case tanpa(HariTanpaAjakan)

        var id: Date { waktu }
        var waktu: Date {
            switch self {
            case .ajakan(let satu): satu.waktu
            case .tanpa(let satu): satu.waktu
            }
        }
    }

    private var baris: [Baris] {
        (ajakan.map(Baris.ajakan) + tanpa.map(Baris.tanpa)).sorted { $0.waktu > $1.waktu }.prefix(7).map {
            $0
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            if baris.isEmpty {
                Text("Belum ada ajakan.").gayaKeterangan()
            }
            ForEach(baris) { satu in
                HStack(spacing: 14) {
                    switch satu {
                    case .ajakan(let satu):
                        Lencana(gambar: Image(.ikonBell), gaya: .lavender)
                        teks(
                            denganAngka
                                ? Text(
                                    "\(hari(satu.waktu)), \(satu.bpm) bpm pukul \(satu.waktuUkur.jam(di: .current))"
                                )
                                : Text("\(hari(satu.waktu)), ada ajakan"), hasil(satu))
                    case .tanpa(let satu):
                        Lencana(gambar: Image(.ikonBellOff), gaya: .lembut)
                        teks(
                            Text("\(hari(satu.waktu)), tidak ada ajakan"),
                            alasan(satu.alasan))
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .kartu(radius: Ukuran.radiusKartu)
    }

    private func teks(_ judul: Text, _ keterangan: Text) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            judul.font(.callout.weight(.semibold)).foregroundStyle(Color(.teksUtama))
            keterangan.gayaKeterangan()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Nama hari saja hanya jelas dalam seminggu terakhir.
    private func hari(_ waktu: Date) -> String {
        let awal = Calendar.teduh.tujuhHari(sampai: .now)[0]
        return waktu >= awal
            ? waktu.formatted(.dateTime.weekday(.wide))
            : waktu.formatted(.hariTanggal)
    }

    private func hasil(_ satu: Ajakan) -> Text {
        switch (satu.dibuka, satu.ketepatan) {
        case (_, .pas): Text("Kamu buka, dan waktunya pas.")
        case (_, .kurangPas): Text("Kamu buka, tapi waktunya kurang pas.")
        case (true, nil): Text("Kamu buka.")
        case (false, nil): Text("Nggak dibuka, nggak dikirim ulang.")
        }
    }

    private func alasan(_ satu: AlasanLewat) -> Text {
        switch satu {
        case .sedangBergerak: Text("Kamu lagi bergerak saat diukur.")
        case .gerakTidakJelas: Text("Tidak jelas kamu sedang diam atau bergerak.")
        case .datanyaTerlambat: Text("Datanya terlambat sampai.")
        case .sepertiBiasa: Text("Detakmu seperti biasanya.")
        case .polaBelumCukup: Text("Teduh masih mengenal polamu saat diam.")
        case .waktuTenang: Text("Sedang waktu tenangmu.")
        case .dijeda: Text("Ajakan sedang dijeda.")
        case .baruBerlatih: Text("Kamu baru saja berlatih.")
        case .jamKurangPas: Text("Jam ini pernah kurang pas buatmu.")
        case .hariTanpaAjakan, .sudahAda, .mati: Text("Ada hari yang sengaja tanpa ajakan.")
        }
    }
}
