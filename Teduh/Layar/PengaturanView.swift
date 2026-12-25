import SwiftUI

/// Rancangan kendali data (R6). Belum tersambung ke penyimpanan maupun HealthKit.
struct PengaturanView: View {
    @State private var simpanRiwayat = true
    @State private var bukaAngkaLangsung = false
    @State private var konfirmasiHapus = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                } header: {
                    JudulLayar(judul: "Pengaturan", keterangan: Text("Riwayat dan data tubuhmu."))
                        .textCase(nil)
                        .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 0, trailing: 8))
                }
                Section {
                    Toggle("Simpan riwayat", isOn: $simpanRiwayat).tint(Color(.sakelar))
                    Toggle("Langsung tampilkan angka", isOn: $bukaAngkaLangsung).tint(Color(.sakelar))
                } footer: {
                    Text("Riwayat disimpan 30 hari di iPhone dan Apple Watch, tidak di iCloud.")
                        .foregroundStyle(Color(.teksKedua))
                }
                .listRowBackground(Color(.kartuTeduh))
                Section {
                    Button("Atur akses data") {}
                } header: {
                    Text("Apple Health").foregroundStyle(Color(.teksKedua))
                }
                .listRowBackground(Color(.kartuTeduh))
                Section {
                    Button("Hapus semua riwayat", role: .destructive) { konfirmasiHapus = true }
                } footer: {
                    Text("Data di Apple Health tidak ikut terhapus.")
                        .foregroundStyle(Color(.teksKedua))
                }
                .listRowBackground(Color(.kartuTeduh))
                BagianBantuanMedis()
                    .listRowBackground(Color(.kartuTeduh))
            }
            .latarTeduh()
            .contentMargins(.top, 8, for: .scrollContent)
            .tint(.accentColor)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .confirmationDialog(
                "Hapus semua riwayat?", isPresented: $konfirmasiHapus, titleVisibility: .visible
            ) {
                Button("Hapus riwayat", role: .destructive) {}
            } message: {
                Text("Momen di iPhone dan Apple Watch akan dihapus dan tidak bisa dikembalikan.")
            }
        }
    }
}

/// Teks usulan PRD bagian 9. Wajib ditinjau klinisi sebelum rilis.
private struct BagianBantuanMedis: View {
    var body: some View {
        Section {
            Text(
                "Teduh tidak dapat menilai keadaan darurat. Jika kamu mengalami nyeri dada mendadak yang menetap atau sangat sulit bernapas, segera cari bantuan medis darurat setempat."
            )
        } header: {
            Text("Bantuan medis").foregroundStyle(Color(.teksKedua))
        }
    }
}
