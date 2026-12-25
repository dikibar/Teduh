import SwiftUI
import TeduhAplikasi
import TeduhCore

enum TujuanProfil: Hashable {
    case jawaban
    case pertanyaan(Jawaban.Pertanyaan)
}

struct ProfilView: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(LayananAjakan.self) private var layanan
    @Binding var jalur: [TujuanProfil]
    let lanjutkanPertanyaan: () -> Void
    let bukaJurnal: () -> Void
    let cariBantuan: () -> Void
    let aturAjakan: () -> Void
    @State private var menjeda = false
    @State private var konfirmasiHapus = false
    @State private var detakGagal = false

    var body: some View {
        NavigationStack(path: $jalur) {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    JudulLayar(judul: "Profil", keterangan: Text("Semua di sini bisa kamu ubah kapan saja."))
                        .padding(.leading, 8)
                        .padding(.bottom, 4)
                    Button(action: cariBantuan) {
                        BarisLencana(
                            gambar: .ikonPhone, gaya: .mawarTerang, judul: Text("Cari bantuan"),
                            keterangan: Text("Healing119 dan orang tepercaya"), warna: Color(.mawar)
                        ) { Panah() }
                    }
                    .buttonStyle(.tekan)
                    barisJawaban
                    Button(action: bukaJurnal) {
                        BarisLencana(
                            gambar: .ikonBook, judul: Text("Jurnal tersimpan"),
                            keterangan: Text("Hanya di iPhone ini")
                        ) { Panah() }
                    }
                    .buttonStyle(.tekan)
                    JudulBagian(judul: "Ajakan").padding(.top, 10)
                    Button(action: aturAjakan) {
                        BarisLencana(
                            gambar: .ikonBell, judul: Text("Atur ajakan"),
                            keterangan: Text(
                                ruang.pengaturanAjakan.ringkas(adaAcara: ruang.bekal.acaraTerdekat() != nil))
                        ) { Panah() }
                    }
                    .buttonStyle(.tekan)
                    BarisSakelar(
                        gambar: .ikonPulse, judul: "Data detak jantung",
                        keterangan: Text("Buat lihat polamu sendiri"), menyala: detak)
                    barisJeda
                    JudulBagian(judul: "Selalu tanya dulu").padding(.top, 10)
                    BarisLencana(
                        gambar: .ikonPin, judul: Text("Lokasi"),
                        keterangan: Text("Nggak dikirim tanpa izinmu"))
                    JudulBagian(judul: "Riwayat dan bantuan").padding(.top, 10)
                    KartuBantuanMedis()
                    Text(
                        "Riwayat disimpan 30 hari di iPhone dan Apple Watch, tidak di iCloud. Data di Apple Health tidak ikut terhapus."
                    )
                    .gayaKeterangan()
                    .padding(.horizontal, 8)
                    .padding(.top, 6)
                    Button("Hapus semua riwayat", role: .destructive) { konfirmasiHapus = true }
                        .font(.body.weight(.medium))
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
            }
            .diAtasBilahTab()
            .background(Color(.latarTeduh))
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: TujuanProfil.self) { tujuan in
                switch tujuan {
                case .jawaban: JawabanmuView()
                case .pertanyaan(let satu): UbahJawabanView(pertanyaan: satu)
                }
            }
            .task { await layanan.cocokkanIzin() }
            .sheet(isPresented: $menjeda) { JedaAjakanView() }
            .confirmationDialog(
                "Hapus semua riwayat?", isPresented: $konfirmasiHapus, titleVisibility: .visible
            ) {
                Button("Hapus riwayat", role: .destructive) { ruang.hapusRiwayat() }
            } message: {
                Text(
                    "Latihan, momen, dan ajakan di iPhone dan Apple Watch akan dihapus dan tidak bisa dikembalikan."
                )
            }
            .peringatanDetakGagal($detakGagal)
        }
    }

    @ViewBuilder private var barisJawaban: some View {
        if ruang.jawaban.lengkap {
            NavigationLink(value: TujuanProfil.jawaban) {
                BarisLencana(
                    gambar: .ikonSliders, judul: Text("Jawabanmu"),
                    keterangan: Text("Semua pertanyaan sudah dijawab")
                ) { Panah() }
            }
            .buttonStyle(.tekan)
        } else {
            Button(action: lanjutkanPertanyaan) {
                BarisLencana(
                    gambar: .ikonSliders, judul: Text("Jawabanmu"),
                    keterangan: Text(
                        "\(ruang.jawaban.jumlahTerjawab) dari \(Jawaban.Pertanyaan.allCases.count) pertanyaan sudah dijawab"
                    )
                ) { Panah() }
            }
            .buttonStyle(.tekan)
        }
    }

    @ViewBuilder private var barisJeda: some View {
        let dijeda = ruang.pengaturanAjakan.dijeda(pada: .now)
        Button {
            if dijeda { ruang.akhiriJeda() } else { menjeda = true }
        } label: {
            BarisLencana(
                gambar: .ikonBellOff, judul: Text("Jeda ajakan"),
                keterangan: ruang.pengaturanAjakan.keteranganJeda(pada: .now)
            ) {
                if dijeda {
                    Text("Nyalakan").font(.subheadline.weight(.medium)).foregroundStyle(
                        Color(.diAtasLavender))
                } else {
                    Panah()
                }
            }
        }
        .buttonStyle(.tekan)
    }

    private var detak: Binding<Bool> {
        Binding {
            ruang.pengaturanAjakan.detak
        } set: { baru in
            Task { detakGagal = await !layanan.ubahDetak(baru) }
        }
    }
}

/// Teks usulan PRD bagian 9. Wajib ditinjau klinisi sebelum rilis.
private struct KartuBantuanMedis: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Bantuan medis").font(.body.weight(.semibold)).foregroundStyle(Color(.teksUtama))
            Text(
                "Teduh tidak dapat menilai keadaan darurat. Jika kamu mengalami nyeri dada mendadak yang menetap atau sangat sulit bernapas, segera cari bantuan medis darurat setempat."
            )
            .gayaKeterangan()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .kartu()
    }
}
