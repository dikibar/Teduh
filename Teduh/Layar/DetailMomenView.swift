import SwiftUI
import TeduhCore

enum KeadaanDetak: Equatable {
    case memuat
    case ada([SampelDetak])
    /// Bisa berarti tidak ada sampel atau akses tidak tersedia. Apple tidak memberi tahu bedanya.
    case kosong
    case gagal
    /// Pengguna belum menyalakan data detak di Teduh.
    case mati
}

/// Memisahkan tiga hal: catatan pengguna, aktivitas, dan pengukuran Apple Watch.
struct DetailMomenView: View {
    let momen: Momen
    let detak: KeadaanDetak
    var angkaAwalnyaTerbuka = false
    var cobaLagi: () -> Void = {}

    @State private var angkaTerbuka = false

    var body: some View {
        List {
            BagianCatatan(waktu: momen.waktu, zona: momen.zonaWaktu, respons: momen.sesi?.respons)
                .listRowBackground(Color(.kartuTeduh))
            BagianAktivitas(aktivitas: momen.sesi?.aktivitas, status: momen.sesi?.status)
                .listRowBackground(Color(.kartuTeduh))
            BagianTubuh(
                penanda: momen.waktu, zona: momen.zonaWaktu, detak: detak,
                terbuka: $angkaTerbuka, cobaLagi: cobaLagi
            )
            .listRowBackground(Color(.kartuTeduh))
        }
        .latarTeduh()
        .navigationTitle("Momen \(momen.waktu.jam(di: momen.zonaWaktu))")
        .onAppear { angkaTerbuka = angkaAwalnyaTerbuka }
    }
}

private struct BagianCatatan: View {
    let waktu: Date
    let zona: TimeZone
    let respons: Respons?

    var body: some View {
        Section {
            LabeledContent("Ditandai") {
                Text(waktu.jam(di: zona)).monospacedDigit().foregroundStyle(Color(.teksKedua))
            }
            LabeledContent("Tanggapan") {
                Group {
                    if let respons {
                        Text(respons.nama)
                    } else {
                        Text("Belum diisi")
                    }
                }
                .foregroundStyle(Color(.teksKedua))
            }
        } header: {
            Text("Catatanmu").foregroundStyle(Color(.teksKedua))
        }
    }
}

private struct BagianAktivitas: View {
    let aktivitas: Aktivitas?
    let status: StatusSesi?

    var body: some View {
        Section {
            if let aktivitas {
                Label {
                    Text(aktivitas.nama)
                } icon: {
                    Image(aktivitas.ikon).resizable().frame(width: 22, height: 22)
                }
                if status == .terputus {
                    Text("Berhenti lebih awal")
                        .foregroundStyle(Color(.teksKedua))
                }
            } else {
                Text("Hanya ditandai, tanpa latihan.")
                    .foregroundStyle(Color(.teksKedua))
            }
        } header: {
            Text("Aktivitas").foregroundStyle(Color(.teksKedua))
        }
    }
}

/// Saat tertutup, angka tidak ada di layar maupun di pohon aksesibilitas (R6).
private struct BagianTubuh: View {
    let penanda: Date
    let zona: TimeZone
    let detak: KeadaanDetak
    @Binding var terbuka: Bool
    let cobaLagi: () -> Void

    var body: some View {
        Section {
            if terbuka {
                IsiDetak(penanda: penanda, zona: zona, detak: detak, cobaLagi: cobaLagi)
                Button("Sembunyikan angka") { terbuka = false }
            } else {
                Button("Lihat data tubuh") { terbuka = true }
            }
        } header: {
            Text("Pengukuran Apple Watch").foregroundStyle(Color(.teksKedua))
        } footer: {
            if terbuka {
                Text("Angka ini tidak menjelaskan penyebab perasaanmu dan bukan penilaian kesehatan.")
                    .foregroundStyle(Color(.teksKedua))
            } else {
                Text("Angka disembunyikan sampai kamu ingin melihatnya.")
                    .foregroundStyle(Color(.teksKedua))
            }
        }
    }
}

private struct IsiDetak: View {
    let penanda: Date
    let zona: TimeZone
    let detak: KeadaanDetak
    let cobaLagi: () -> Void

    var body: some View {
        switch detak {
        case .memuat:
            ProgressView("Membaca Apple Health")
        case .ada(let sampel):
            GrafikDetak(penanda: penanda, zona: zona, sampel: sampel)
        case .kosong:
            Text("Belum ada data pada rentang ini.")
                .foregroundStyle(Color(.teksKedua))
        case .gagal:
            Text("Data belum bisa dibaca.")
            Button("Coba lagi", action: cobaLagi)
        case .mati:
            Text("Data detak jantung belum dinyalakan. Kamu bisa menyalakannya di Profil.")
                .foregroundStyle(Color(.teksKedua))
        }
    }
}
