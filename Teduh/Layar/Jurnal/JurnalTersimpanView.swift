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
                    .background(Color(.langitJurnal), in: .rect(cornerRadius: 22))
                    if ruang.jurnal.isEmpty {
                        Text("Belum ada jurnal yang kamu simpan.")
                            .font(.subheadline)
                            .foregroundStyle(Color(.teksKedua))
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
            Text(jurnal.dibuat, format: .dateTime.weekday(.wide).day().month(.wide))
                .font(.subheadline)
                .foregroundStyle(Color(.teksKedua))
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
        .contentShape(.rect(cornerRadius: 22))
        .accessibilityElement(children: .combine)
    }
}

private struct BacaJurnalView: View {
    let jurnal: Jurnal
    let kembali: () -> Void
    let hapus: () -> Void
    @State private var menghapus = false

    private var tanggal: String { jurnal.dibuat.formatted(.dateTime.day().month(.wide)) }

    var body: some View {
        LayarSesi(judul: "\(tanggal)", tutup: kembali) {
            TombolBulat(judul: "Hapus jurnal", gambar: Image(.ikonTrash)) { menghapus = true }
        } isi: {
            VStack(alignment: .leading, spacing: 20) {
                ForEach(Array(jurnal.bagian.enumerated()), id: \.offset) { _, satu in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(satu.pertanyaan).font(.subheadline).foregroundStyle(Color(.teksKedua))
                        Text(satu.jawaban).font(.callout).foregroundStyle(Color(.teksUtama)).textSelection(
                            .enabled)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 28)
            .padding(.vertical, 24)
            Spacer(minLength: 0)
        } bawah: {
        }
        .sheet(isPresented: $menghapus) { HapusJurnalView(tanggal: tanggal, hapus: hapus) }
    }
}

struct HapusJurnalView: View {
    @Environment(\.dismiss) private var tutup
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let tanggal: String
    let hapus: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 18) {
                    if !ukuranTeks.isAccessibilitySize {
                        Image(.tokohJurnal).resizable().scaledToFit().frame(height: 88).accessibilityHidden(
                            true)
                    }
                    JudulTengah(
                        judul: Text("Hapus jurnal \(tanggal)?"),
                        keterangan: Text("Jurnal ini hilang dari iPhone dan tidak bisa dikembalikan."))
                }
                .padding(.horizontal, 20)
                .padding(.top, 36)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 10) {
                Button("Hapus jurnal") {
                    tutup()
                    hapus()
                }
                .buttonStyle(.pilTinta)
                Button("Batal") { tutup() }.buttonStyle(.pilGaris)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Color(.latarTeduh))
        .presentationDetents([.height(430), .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(36)
    }
}
