import Charts
import SwiftUI
import TeduhAplikasi
import TeduhCore

struct DataDetakView: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(TinjauanDetak.self) private var tinjauan
    @State private var detak = KeadaanDetak<DetakSepekan>.memuat

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Detak saat diam")
                            .font(.title3.bold())
                            .foregroundStyle(Color(.teksUtama))
                            .accessibilityAddTraits(.isHeader)
                        Text("Rentang harian dari Apple Watch, dalam bpm")
                            .gayaKeterangan()
                    }
                    isi
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .kartu(radius: Ukuran.radiusKartu)
                JudulBagian(judul: "Riwayat ajakan").padding(.top, 6)
                RiwayatAjakan(
                    ajakan: ruang.ajakan, tanpa: ruang.hariTanpaAjakan,
                    denganAngka: ruang.pengaturanAjakan.detak)
                BarisInfo(gambar: .ikonInfo, teks: Text("Ini kebiasaanmu saat diam, bukan batas aman."))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Color(.latarTeduh))
        .navigationTitle("Data detak jantung")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .task(id: ruang.pengaturanAjakan.detak) { await muat() }
    }

    @ViewBuilder private var isi: some View {
        switch detak {
        case .memuat:
            ProgressView().frame(maxWidth: .infinity, minHeight: 160)
        case .ada(let sepekan):
            GrafikRentang(hari: sepekan.hari, pola: sepekan.pola, hariAjakan: hariAjakan)
        case .kosong:
            Text("Belum ada pengukuran saat diam dalam tujuh hari terakhir.")
                .gayaKeterangan()
        case .gagal:
            Text("Data belum bisa dibaca.").font(.subheadline)
            Button("Coba lagi") { Task { await muat() } }.frame(minHeight: 44)
        case .mati:
            Text("Data detak jantung belum dinyalakan. Kamu bisa menyalakannya di Profil.")
                .gayaKeterangan()
        }
    }

    private var hariAjakan: Set<Date> { Set(ruang.ajakan.map { Calendar.teduh.startOfDay(for: $0.waktu) }) }

    private func muat() async {
        detak = .memuat
        detak = await tinjauan.sepekan()
    }
}
