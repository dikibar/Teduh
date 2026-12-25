import SwiftUI
import TeduhAplikasi
import TeduhCore

struct JurnalTersimpanView: View {
    @Environment(RuangTeduh.self) private var ruang
    let tutup: () -> Void
    let tulis: () -> Void
    @State var terbuka: Jurnal?

    var body: some View {
        if let terbuka {
            BacaJurnalView(
                jurnal: terbuka, kembali: { self.terbuka = nil },
                hapus: {
                    ruang.hapus(terbuka)
                    self.terbuka = nil
                })
        } else {
            LayarSesi(judul: "Jurnal tersimpan", tutup: tutup) {
                TombolBulat(judul: "Tulis jurnal baru", gambar: Image(.ikonPlus), aksi: tulis)
            } isi: {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 16) {
                        Image(.ikonLock).resizable().frame(width: 22, height: 22).accessibilityHidden(true)
                        Text("Tersimpan di iPhone ini untuk kamu baca lagi. Tidak dibaca AI.")
                            .font(.subheadline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .foregroundStyle(Color(.diAtasLangit))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(Color(.langitJurnal), in: .rect(cornerRadius: Ukuran.radiusBaris))
                    if ruang.jurnal.isEmpty {
                        Text("Belum ada jurnal yang kamu simpan.")
                            .gayaKeterangan()
                            .frame(maxWidth: .infinity)
                            .padding(.top, 24)
                    }
                    ForEach(perBulan, id: \.awal) { bulan in
                        Text(bulan.awal, format: format(bulan.awal))
                            .font(.title3.bold())
                            .foregroundStyle(Color(.teksUtama))
                            .accessibilityAddTraits(.isHeader)
                            .padding(.leading, 8)
                            .padding(.top, 6)
                        ForEach(bulan.isi) { satu in
                            Button {
                                terbuka = satu
                            } label: {
                                BarisJurnal(jurnal: satu)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                Spacer(minLength: 0)
            } bawah: {
            }
        }
    }

    private var perBulan: [(awal: Date, isi: [Jurnal])] {
        Dictionary(grouping: ruang.jurnal) {
            Calendar.teduh.dateInterval(of: .month, for: $0.dibuat)?.start ?? $0.dibuat
        }
        .map { ($0.key, $0.value.sorted { $0.dibuat > $1.dibuat }) }
        .sorted { $0.awal > $1.awal }
    }

    /// Tahun hanya ditulis bila bukan tahun ini.
    private func format(_ awal: Date) -> Date.FormatStyle {
        let bulan = Date.FormatStyle.dateTime.month(.wide)
        return Calendar.teduh.isDate(awal, equalTo: .now, toGranularity: .year) ? bulan : bulan.year()
    }
}

private struct BarisJurnal: View {
    let jurnal: Jurnal

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(jurnal.dibuat, format: .hariTanggal)
                .gayaKeterangan()
            Text(jurnal.bagian.first?.jawaban ?? "")
                .font(.callout)
                .foregroundStyle(Color(.teksUtama))
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .kartu()
        .contentShape(.rect(cornerRadius: Ukuran.radiusBaris))
        .accessibilityElement(children: .combine)
    }
}
