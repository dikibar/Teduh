import SwiftUI
import TeduhCore

struct AturAjakanView: View {
    @Binding var draf: AlurAjakan.Draf
    @Binding var detak: Bool
    /// Bekal berpengingat yang paling dekat.
    let acara: Bekal?
    let tenang: WaktuTenang?
    let kembali: () -> Void
    let ubahJam: () -> Void
    let bukaBekal: () -> Void
    let tentangDetak: () -> Void
    let simpan: () -> Void

    var body: some View {
        LayarSesi(judul: "Ajakan", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(spacing: 10) {
                KepalaAjakan(
                    judul: "Kapan Teduh boleh mengajakmu?",
                    keterangan: "Paling banyak sekali sehari. Boleh juga nggak sama sekali.")
                VStack(spacing: 14) {
                    IsiSakelar(
                        gambar: .ikonClock, judul: "Jam pilihanku", keterangan: Text(draf.jam.ringkas),
                        menyala: $draf.jam.menyala)
                    if draf.jam.menyala {
                        Button("Ubah jam", action: ubahJam)
                            .buttonStyle(.pilLavender)
                            .transition(.opacity)
                    }
                }
                .kartuAjakan()
                IsiSakelar(
                    gambar: .ikonRantang, gaya: .toska, judul: "Sebelum acara di bekal",
                    keterangan: keteranganAcara, menyala: $draf.bekal, buka: bukaBekal
                )
                .kartuAjakan()
                IsiSakelar(
                    gambar: .ikonPulse, gaya: .mawar, judul: "Dari detak jantung",
                    keterangan: Text("Masih percobaan"), menyala: $detak, buka: tentangDetak
                )
                .kartuAjakan()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .animation(.pilih, value: draf.jam.menyala)
            Spacer(minLength: 0)
        } bawah: {
            if let jam = tenang?.keterangan {
                BarisInfo(
                    gambar: .ikonMoon,
                    teks: Text("Di jam tenangmu, \(String(localized: jam)), Teduh nggak mengajak.")
                )
                .padding(.horizontal, 8)
            }
            Button("Simpan", action: simpan).buttonStyle(.pilTinta)
        }
    }

    private var keteranganAcara: Text {
        guard let acara, let pengingat = acara.pengingat else { return Text("Belum ada acara yang dipasang") }
        return Text(verbatim: "\(acara.kalau.nama), \(pengingat.acara.hariDanJam(dari: .now))")
    }
}

/// Judul besar layar pengaturan ajakan.
struct KepalaAjakan: View {
    let judul: LocalizedStringResource
    let keterangan: LocalizedStringResource

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(judul).gayaJudul().frame(maxWidth: 300, alignment: .leading)
            Text(keterangan).font(.body).foregroundStyle(Color(.teksKedua))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.bottom, 6)
    }
}

extension View {
    fileprivate func kartuAjakan() -> some View {
        padding(16).kartu(radius: Ukuran.radiusSorotan)
    }
}
