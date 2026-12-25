import SwiftUI
import TeduhCore

enum TujuanProfil: Hashable {
    case jawaban
    case pertanyaan(Jawaban.Pertanyaan)
}

struct ProfilView: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(LayananAjakan.self) private var layanan
    let lanjutkanPertanyaan: () -> Void
    let bukaJurnal: () -> Void
    @State private var menjeda = false
    @State private var konfirmasiHapus = false
    @State private var perluPengaturan = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    JudulLayar(judul: "Profil", keterangan: Text("Semua di sini bisa kamu ubah kapan saja."))
                        .padding(.leading, 8)
                        .padding(.bottom, 4)
                    barisJawaban
                    Button(action: bukaJurnal) {
                        BarisLencana(
                            gambar: .ikonBook, judul: Text("Jurnal tersimpan"),
                            keterangan: Text("Hanya di iPhone ini")
                        ) { Panah() }
                    }
                    .buttonStyle(.plain)
                    JudulBagian(judul: "Ajakan").padding(.top, 10)
                    BarisSakelar(
                        gambar: .ikonBell, judul: "Notifikasi", keterangan: keteranganNotifikasi,
                        menyala: notifikasi)
                    BarisSakelar(
                        gambar: .ikonPulse, judul: "Data detak jantung",
                        keterangan: Text("Untuk membandingkan pola saat diam"), menyala: detak)
                    barisJeda
                    JudulBagian(judul: "Selalu tanya dulu").padding(.top, 10)
                    BarisLencana(
                        gambar: .ikonPin, judul: Text("Lokasi"),
                        keterangan: Text("Kamu sendiri yang mengirimnya dari aplikasi Pesan"))
                    JudulBagian(judul: "Riwayat dan bantuan").padding(.top, 10)
                    KartuBantuanMedis()
                    Text(
                        "Riwayat disimpan 30 hari di iPhone dan Apple Watch, tidak di iCloud. Data di Apple Health tidak ikut terhapus."
                    )
                    .font(.subheadline)
                    .foregroundStyle(Color(.teksKedua))
                    .padding(.horizontal, 8)
                    .padding(.top, 6)
                    Button("Hapus semua riwayat", role: .destructive) { konfirmasiHapus = true }
                        .font(.callout.weight(.medium))
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
            }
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
            .alert("Notifikasi dimatikan di iPhone", isPresented: $perluPengaturan) {
                Button("Buka Pengaturan") {
                    if let alamat = URL(string: UIApplication.openNotificationSettingsURLString) {
                        UIApplication.shared.open(alamat)
                    }
                }
                Button("Nanti saja", role: .cancel) {}
            } message: {
                Text("Nyalakan notifikasi Teduh di Pengaturan, lalu coba lagi.")
            }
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
            .buttonStyle(.plain)
        } else {
            Button(action: lanjutkanPertanyaan) {
                BarisLencana(
                    gambar: .ikonSliders, judul: Text("Jawabanmu"),
                    keterangan: Text("\(ruang.jawaban.jumlahTerjawab) dari 6 pertanyaan sudah dijawab")
                ) { Panah() }
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder private var barisJeda: some View {
        let dijeda = ruang.pengaturanAjakan.dijeda(pada: .now)
        Button {
            if dijeda { ruang.pengaturanAjakan.akhiriJeda(pada: .now) } else { menjeda = true }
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
        .buttonStyle(.plain)
    }

    private var keteranganNotifikasi: Text {
        if !ruang.jawaban.lengkap { return Text("Bisa dinyalakan setelah 6 pertanyaan dijawab") }
        if ruang.jawaban.ajakan == .jangan { return Text("Mati, karena kamu memilih Jangan dulu") }
        return ruang.jawaban.ajakan == .jarang
            ? Text("Lebih jarang dari sekali sehari") : Text("Paling banyak sekali sehari")
    }

    private var notifikasi: Binding<Bool> {
        Binding {
            ruang.pengaturanAjakan.notifikasi
        } set: { baru in
            guard ruang.jawaban.lengkap || !baru else { return lanjutkanPertanyaan() }
            Task { if await !layanan.ubahNotifikasi(baru) { perluPengaturan = true } }
        }
    }

    private var detak: Binding<Bool> {
        Binding {
            ruang.pengaturanAjakan.detak
        } set: { baru in
            Task { _ = await layanan.ubahDetak(baru) }
        }
    }
}

private struct JawabanmuView: View {
    @Environment(RuangTeduh.self) private var ruang

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Saran Teduh mengikuti jawabanmu")
                        .font(.title.bold())
                        .foregroundStyle(Color(.teksUtama))
                        .accessibilityAddTraits(.isHeader)
                    Text("Ketuk untuk mengubah, sarannya akan ikut.")
                        .font(.subheadline)
                        .foregroundStyle(Color(.teksKedua))
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 6)
                ForEach(Jawaban.Pertanyaan.allCases) { satu in
                    NavigationLink(value: TujuanProfil.pertanyaan(satu)) {
                        BarisLencana(
                            gambar: satu.ikon, judul: Text(satu.namaPendek),
                            keterangan: ruang.jawaban.ringkas(satu).map { Text(verbatim: $0) }
                                ?? Text("Belum dijawab")
                        ) { Panah() }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Color(.latarTeduh))
        .navigationTitle("Jawabanmu")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
    }
}

private struct UbahJawabanView: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(LayananAjakan.self) private var layanan
    @Environment(\.dismiss) private var tutup
    let pertanyaan: Jawaban.Pertanyaan
    /// Baru berlaku setelah disimpan, jadi jawaban lama tidak hilang di tengah jalan.
    @State private var jawaban = Jawaban()

    var body: some View {
        LembarPertanyaan(pertanyaan: pertanyaan, jawaban: $jawaban, diProfil: true) {
            Button("Simpan") {
                ruang.jawaban = jawaban
                Task { await layanan.cocokkanIzin() }
                tutup()
            }
            .buttonStyle(.pilTinta)
            .disabled(!jawaban.terjawab(pertanyaan))
            .opacity(jawaban.terjawab(pertanyaan) ? 1 : 0.4)
        }
        .onAppear { jawaban = ruang.jawaban }
        .navigationTitle(Text(pertanyaan.namaPendek))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
    }
}

/// Teks usulan PRD bagian 9. Wajib ditinjau klinisi sebelum rilis.
private struct KartuBantuanMedis: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Bantuan medis").font(.callout.weight(.semibold)).foregroundStyle(Color(.teksUtama))
            Text(
                "Teduh tidak dapat menilai keadaan darurat. Jika kamu mengalami nyeri dada mendadak yang menetap atau sangat sulit bernapas, segera cari bantuan medis darurat setempat."
            )
            .font(.subheadline)
            .foregroundStyle(Color(.teksKedua))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .kartu()
    }
}
