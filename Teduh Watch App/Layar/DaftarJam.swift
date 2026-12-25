import SwiftUI
import TeduhAplikasi
import TeduhCore

struct DaftarJam: View {
    @Environment(RuangJam.self) private var ruang
    var awal = false

    private enum Isi: Hashable {
        case latihan(Aktivitas)
        case panik, titip, bekal
    }

    /// Yang sudah disarankan di layar pertama tidak diulang.
    private var pilihan: [Isi] {
        let urutan: [Isi] =
            awal
            ? [
                .latihan(.amatiSekitar), .latihan(.aturNapas), .latihan(.getaranTenang), .panik,
                .latihan(.suaraTenang), .latihan(.pesanDiri), .titip, .bekal, .latihan(.orangTepercaya),
            ]
            : [
                .panik, .latihan(.getaranTenang), .latihan(.suaraTenang), .latihan(.aturNapas),
                .latihan(.amatiSekitar), .latihan(.pesanDiri), .titip, .bekal, .latihan(.orangTepercaya),
            ]
        return urutan.filter { awal || $0 != ruang.saran.map(Isi.latihan) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                if !ruang.ponselTerjangkau {
                    HStack(spacing: 8) {
                        Image(.ikonOffline).resizable().frame(width: 16, height: 16).accessibilityHidden(true)
                        Text("Bisa tanpa iPhone").font(.footnote)
                    }
                    .foregroundStyle(Color(.teksLembut))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 6)
                } else if awal {
                    Text("Pilih sendiri, atau jawab dulu di iPhone.")
                        .font(.footnote)
                        .foregroundStyle(Color(.teksLembut))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 6)
                }
                ForEach(pilihan, id: \.self, content: baris)
                NavigationLink("Tandai momen", value: Tujuan.penanda).buttonStyle(.gelap)
            }
        }
        .judulJam(awal ? "Teduh" : "Pilih yang lain", bisaKembali: !awal)
    }

    @ViewBuilder private func baris(_ isi: Isi) -> some View {
        switch isi {
        case .latihan(let satu):
            baris(Text(satu.nama), keterangan(satu), satu.karakter, ke: .latihan(satu))
        case .panik: baris(Text("Aku lagi panik"), nil, .sekitar, ke: .panik)
        case .titip:
            baris(
                Text("Titip khawatir"),
                ruang.titipan.bisaDibuka(pada: .now).isEmpty ? nil : Text("Waktunya buka titipan"),
                .titip, ke: .titip)
        case .bekal: baris(Text("Bekal"), nil, .bekal, ke: .daftarBekal)
        }
    }

    private func baris(_ judul: Text, _ keterangan: Text?, _ karakter: Karakter, ke tujuan: Tujuan)
        -> some View
    {
        NavigationLink(value: tujuan) {
            BarisJam(judul: judul, keterangan: keterangan) {
                TokohHidup(tokoh: karakter, cara: .diam, lebar: karakter.lebarDiBaris)
                    .frame(width: 40)
            }
        }
        .buttonStyle(.barisJam)
    }

    private func keterangan(_ aktivitas: Aktivitas) -> Text? {
        let tanpaPonsel = !ruang.ponselTerjangkau
        return switch aktivitas {
        case .amatiSekitar: tanpaPonsel ? Text("Siap dipakai") : Text("3 menit")
        case .aturNapas: tanpaPonsel ? Text("Siap dipakai") : Text("Ikuti ritmemu")
        case .getaranTenang: tanpaPonsel ? Text("Siap dipakai") : Text("Tanpa ritme")
        case .suaraTenang:
            tanpaPonsel
                ? Text("\(Suara.tersedia.count) suara siap diputar")
                : Text("\(Suara.tersedia.count) suara di jam")
        case .pesanDiri: ruang.pesan.isEmpty ? Text("Tulis di iPhone") : Text("\(ruang.pesan.count) pesan")
        case .orangTepercaya:
            ruang.orang.isEmpty ? Text("Tambah di iPhone") : Text("\(ruang.orang.count) orang")
        case .relaksasiOtot, .jurnal: nil
        }
    }
}

extension Karakter {
    /// Gambarnya paling lebar 40 dan paling tinggi 36, sesuai barisnya.
    fileprivate var lebarDiBaris: CGFloat {
        min(40, 36 * lukisan.ukuran.width / lukisan.ukuran.height)
    }
}
