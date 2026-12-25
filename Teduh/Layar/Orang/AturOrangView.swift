import SwiftUI
import TeduhAplikasi
import TeduhCore

struct AturOrangView: View {
    @Environment(RuangTeduh.self) private var ruang
    let baru: Bool
    let kembali: () -> Void
    @State private var orang: OrangTepercaya
    @State private var konfirmasiHapus = false
    private static let contoh: [(judul: LocalizedStringResource, isi: LocalizedStringResource)] = [
        ("Bisa telepon?", "Aku butuh teman bicara. Kamu bisa telepon sebentar?"),
        ("Temani aku sebentar", "Lagi berat nih. Temani ngobrol sebentar, ya?"),
        ("Aku mau cerita", "Aku mau cerita. Kabari aku kalau kamu lagi longgar, ya."),
    ]

    init(orang: OrangTepercaya, baru: Bool, kembali: @escaping () -> Void) {
        _orang = State(initialValue: orang)
        self.baru = baru
        self.kembali = kembali
    }

    var body: some View {
        LayarSesi(judul: "Pesan untuk \(orang.nama)", tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 18) {
                VStack(spacing: 8) {
                    Avatar(orang: orang, gaya: ruang.gaya(orang), ukuran: 76)
                    Text(orang.nama).font(.title3.bold()).foregroundStyle(Color(.teksUtama))
                    TextField(
                        "Hubungan", text: $orang.hubungan,
                        prompt: Text("Hubungan, misalnya teman dekat").foregroundStyle(Color(.teksKedua))
                    )
                    .gayaKeterangan()
                    .multilineTextAlignment(.center)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
                    .accessibilityLabel("Hubungan")
                }
                .frame(maxWidth: .infinity)
                KolomPesan(judul: "Pesan siap pakai", teks: $orang.pesan)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Bingung mulai dari mana? Coba ini")
                        .gayaKeterangan()
                        .padding(.leading, 8)
                    SusunanAlir(jarakBaris: 8) {
                        ForEach(Self.contoh, id: \.judul.key) { satu in
                            let isi = String(localized: satu.isi)
                            Kepingan(judul: satu.judul, terpilih: orang.pesan == isi) { orang.pesan = isi }
                        }
                    }
                }
                BarisInfo(
                    gambar: .ikonInfo,
                    teks: Text(
                        "Menyimpan \(orang.nama) tidak berarti lokasimu dibagikan. Teduh selalu tanya dulu."))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            Spacer(minLength: 0)
        } bawah: {
            Button("Simpan pesan") {
                ruang.simpan(orang)
                kembali()
            }
            .buttonStyle(.pilTinta)
            if !baru {
                Button("Hapus dari daftar") { konfirmasiHapus = true }.buttonStyle(.pilTenang)
            }
        }
        .confirmationDialog(
            "Hapus \(orang.nama) dari daftar?", isPresented: $konfirmasiHapus, titleVisibility: .visible
        ) {
            Button("Hapus", role: .destructive) {
                ruang.hapus(orang)
                kembali()
            }
        } message: {
            Text("Kontaknya di iPhone tidak ikut terhapus.")
        }
    }
}
