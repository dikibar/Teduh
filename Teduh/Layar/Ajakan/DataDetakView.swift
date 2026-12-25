import Charts
import SwiftUI
import TeduhCore

struct RentangHari: Identifiable, Equatable {
    let tanggal: Date
    let bawah: Double
    let atas: Double
    var id: Date { tanggal }

    /// Hanya sampel saat diam; hari tanpa sampel tidak diperkirakan.
    static func dari(_ sampel: [SampelDetak]) -> [RentangHari] {
        Dictionary(grouping: sampel.filter { $0.gerak == .diam }) { Calendar.teduh.startOfDay(for: $0.waktu) }
            .compactMap { hari, isi in
                guard let bawah = isi.map(\.bpm).min(), let atas = isi.map(\.bpm).max() else { return nil }
                return RentangHari(tanggal: hari, bawah: bawah, atas: atas)
            }
            .sorted { $0.tanggal < $1.tanggal }
    }
}

struct DataDetakView: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(LayananAjakan.self) private var layanan
    var contoh: (hari: [RentangHari], pola: PolaPribadi?)?
    @State private var hari: [RentangHari]?
    @State private var pola: PolaPribadi?
    @State private var gagal = false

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
                            .font(.subheadline)
                            .foregroundStyle(Color(.teksKedua))
                    }
                    isi
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .kartu(radius: 24)
                JudulBagian(judul: "Riwayat ajakan").padding(.top, 6)
                RiwayatAjakan(
                    ajakan: ruang.ajakan, tanpa: ruang.hariTanpaAjakan,
                    denganAngka: contoh != nil || ruang.pengaturanAjakan.detak)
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
        if contoh == nil, !ruang.pengaturanAjakan.detak {
            Text("Data detak jantung belum dinyalakan. Kamu bisa menyalakannya di Profil.")
                .font(.subheadline)
                .foregroundStyle(Color(.teksKedua))
        } else if gagal {
            Text("Data belum bisa dibaca.").font(.subheadline)
            Button("Coba lagi") { Task { await muat() } }.frame(minHeight: 44)
        } else if let hari {
            if hari.isEmpty {
                Text("Belum ada pengukuran saat diam dalam tujuh hari terakhir.")
                    .font(.subheadline)
                    .foregroundStyle(Color(.teksKedua))
            } else {
                GrafikRentang(hari: hari, pola: pola, hariAjakan: hariAjakan)
            }
        } else {
            ProgressView().frame(maxWidth: .infinity, minHeight: 160)
        }
    }

    private var hariAjakan: Set<Date> { Set(ruang.ajakan.map { Calendar.teduh.startOfDay(for: $0.waktu) }) }

    private func muat() async {
        if let contoh {
            hari = contoh.hari
            pola = contoh.pola
            return
        }
        guard ruang.pengaturanAjakan.detak else { return }
        gagal = false
        do {
            let awal = Calendar.teduh.startOfDay(for: .now).addingTimeInterval(-6 * 86400)
            hari = RentangHari.dari(
                try await PembacaHealthKit().sampel(dalam: DateInterval(start: awal, end: .now)))
            pola = try await layanan.pola()
        } catch {
            gagal = true
        }
    }
}

private struct GrafikRentang: View {
    let hari: [RentangHari]
    let pola: PolaPribadi?
    let hariAjakan: Set<Date>

    private var tujuhHari: [Date] {
        let awal = Calendar.teduh.startOfDay(for: .now)
        return (-6...0).compactMap { Calendar.teduh.date(byAdding: .day, value: $0, to: awal) }
    }

    private var skala: ClosedRange<Double> {
        let nilai =
            hari.flatMap { [$0.bawah, $0.atas] } + (pola.map { [Double($0.bawah), Double($0.atas)] } ?? [])
        return min(
            60, ((nilai.min() ?? 60) / 10).rounded(.down) * 10)...max(
                100, ((nilai.max() ?? 100) / 10).rounded(.up) * 10)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Chart {
                if let pola {
                    RectangleMark(yStart: .value("Bawah", pola.bawah), yEnd: .value("Atas", pola.atas))
                        .foregroundStyle(Color(.polaPribadi))
                        .cornerRadius(8)
                        .accessibilityLabel("Pola pribadimu")
                        .accessibilityValue("\(pola.bawah) sampai \(pola.atas) bpm")
                }
                ForEach(tujuhHari, id: \.self) { tanggal in
                    if let satu = hari.first(where: { $0.tanggal == tanggal }) {
                        let diajak = hariAjakan.contains(tanggal)
                        BarMark(
                            x: .value("Hari", tanggal, unit: .day), yStart: .value("Bawah", satu.bawah - 1),
                            yEnd: .value("Atas", satu.atas + 1), width: 14
                        )
                        .clipShape(.capsule)
                        .foregroundStyle(diajak ? Color(.violet) : Color(.batangDetak))
                        .accessibilityLabel(
                            Text(tanggal, format: .dateTime.weekday(.wide).day().month(.wide))
                        )
                        .accessibilityValue(
                            diajak
                                ? Text("\(Int(satu.bawah)) sampai \(Int(satu.atas)) bpm, ada ajakan")
                                : Text("\(Int(satu.bawah)) sampai \(Int(satu.atas)) bpm"))
                        if diajak {
                            // Lonceng, supaya hari dengan ajakan tidak hanya dibedakan oleh warna.
                            PointMark(
                                x: .value("Hari", tanggal, unit: .day), y: .value("Atas", satu.atas + 1)
                            )
                            .symbolSize(0)
                            .annotation(position: .top, spacing: 2) {
                                Image(.ikonBell).resizable().frame(width: 11, height: 11)
                                    .foregroundStyle(Color(.diAtasLavender))
                            }
                            .accessibilityHidden(true)
                        }
                    } else {
                        RuleMark(x: .value("Hari", tanggal, unit: .day))
                            .foregroundStyle(Color(.teksKedua).opacity(0.45))
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [3, 4]))
                            .accessibilityLabel(
                                Text(tanggal, format: .dateTime.weekday(.wide).day().month(.wide))
                            )
                            .accessibilityValue("Belum ada pengukuran")
                    }
                }
            }
            .chartXScale(
                domain: (tujuhHari.first ?? .now)...(tujuhHari.last ?? .now).addingTimeInterval(86400)
            )
            .chartYScale(domain: skala)
            .chartYAxis {
                AxisMarks(position: .leading, values: sumbu) { _ in
                    AxisValueLabel().font(.caption2.weight(.medium)).foregroundStyle(Color(.teksKedua))
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated), centered: true)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color(.teksUtama))
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .frame(height: 140)
            SusunanAlir(jarak: 14, jarakBaris: 6) {
                if let pola {
                    TandaWarna(
                        warna: Color(.batangMembantu),
                        judul: Text("Pola pribadimu \(pola.rentang)"))
                } else {
                    Text("Pola pribadi belum tersedia.").font(.footnote).foregroundStyle(Color(.teksKedua))
                }
                if tujuhHari.contains(where: hariAjakan.contains) {
                    TandaWarna(warna: Color(.violet), judul: Text("Ada ajakan"))
                }
            }
            .accessibilityHidden(true)
        }
    }

    private var sumbu: [Double] {
        [skala.lowerBound, skala.upperBound] + (pola.map { [Double($0.bawah), Double($0.atas)] } ?? [80])
    }
}

struct TandaWarna: View {
    let warna: Color
    let judul: Text

    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(warna).frame(width: 12, height: 12)
            judul.font(.footnote.weight(.medium)).foregroundStyle(Color(.teksKedua))
        }
    }
}

private struct RiwayatAjakan: View {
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
                Text("Belum ada ajakan.").font(.subheadline).foregroundStyle(Color(.teksKedua))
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
        .kartu(radius: 24)
    }

    private func teks(_ judul: Text, _ keterangan: Text) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            judul.font(.callout.weight(.semibold)).foregroundStyle(Color(.teksUtama))
            keterangan.font(.subheadline).foregroundStyle(Color(.teksKedua))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Nama hari saja hanya jelas dalam seminggu terakhir.
    private func hari(_ waktu: Date) -> String {
        let awal = Calendar.teduh.startOfDay(for: .now).addingTimeInterval(-6 * 86400)
        return waktu >= awal
            ? waktu.formatted(.dateTime.weekday(.wide))
            : waktu.formatted(.dateTime.weekday(.wide).day().month(.wide))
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
