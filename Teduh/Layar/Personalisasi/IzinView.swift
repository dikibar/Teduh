import SwiftUI
import TeduhAplikasi
import TeduhCore

struct IzinView: View {
    @Environment(LayananAjakan.self) private var layanan
    let kembali: () -> Void
    let lanjut: () -> Void
    @State private var notifikasi = false
    @State private var detak = false
    @State private var menyimpan = false
    @State private var detakGagal = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TombolBulat(judul: "Kembali", gambar: Image(.ikonArrowLeft), aksi: kembali)
                Spacer()
            }
            .padding(.horizontal, 20)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Dua izin, semuanya terserah kamu")
                            .gayaJudul()
                        Text("Tanpa keduanya pun, kamu tetap bisa berlatih.")
                            .gayaKeterangan()
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 6)
                    BarisSakelar(
                        gambar: .ikonBell, judul: "Notifikasi",
                        keterangan: Text("Paling banyak sekali sehari, tanpa data pribadi."),
                        menyala: $notifikasi)
                    BarisSakelar(
                        gambar: .ikonPulse, judul: "Data detak jantung",
                        keterangan: Text("Dibandingkan dengan pola pribadimu saat diam."), menyala: $detak)
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Biar kamu tahu")
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(Color(.teksUtama))
                            .accessibilityAddTraits(.isHeader)
                        BarisInfo(
                            gambar: .ikonInfo,
                            teks: Text("Detak jantung saja tidak bisa memastikan kamu sedang cemas."))
                        BarisInfo(
                            gambar: .ikonLock,
                            teks: Text("Izin ini terpisah dari lokasi dan jurnal."))
                        BarisInfo(
                            gambar: .ikonClock,
                            teks: Text("Teduh butuh beberapa hari untuk mengenal pola pribadimu."))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .kartu(radius: Ukuran.radiusKartu)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            VStack(spacing: 4) {
                Button("Simpan pilihan") {
                    menyimpan = true
                    Task {
                        // Penolakan baru saja dipilih pengguna di dialog sistem, jadi tidak ditanyakan lagi.
                        if notifikasi { await layanan.ubahNotifikasi(true) }
                        if detak, await !layanan.ubahDetak(true) {
                            detakGagal = true
                        } else {
                            lanjut()
                        }
                    }
                }
                .buttonStyle(.pilTinta)
                Button("Nanti saja", action: lanjut).buttonStyle(.pilTenang)
            }
            .disabled(menyimpan)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .background(Color(.latarTeduh))
        .peringatanDetakGagal($detakGagal, sesudah: lanjut)
    }
}
