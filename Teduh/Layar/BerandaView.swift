import SwiftUI
import TeduhCore

/// Saran utama setelah semua pertanyaan dijawab; sebelum itu, latihan dipilih sendiri.
struct BerandaView: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(Koneksi.self) private var koneksi
    let sekarang: Date
    let mulai: (Aktivitas) -> Void
    let pilihLain: () -> Void
    let lanjutkanPertanyaan: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                JudulLayar(
                    judul: sekarang.salam,
                    keterangan: Text(sekarang, format: .dateTime.weekday(.wide).day().month(.wide))
                )
                .padding(.leading, 8)
                .padding(.bottom, 4)
                if let laci = ruang.laci { CatatanPenyimpanan(laci: laci) }
                if !koneksi.tersambung {
                    BerandaLuring(mulai: mulai)
                } else if let utama = ruang.saran.first {
                    SaranUtama(aktivitas: utama, mulai: { mulai(utama) }, pilihLain: pilihLain)
                    if let tenang = latihanSaatTenang {
                        JudulBagian(judul: "Buat dicoba saat tenang").padding(.top, 6)
                        Button {
                            mulai(tenang)
                        } label: {
                            BarisBergambar(aktivitas: tenang, keterangan: tenang.keterangan(ruang))
                        }
                        .buttonStyle(.plain)
                    }
                } else {
                    LanjutkanPertanyaan(terjawab: ruang.jawaban.jumlahTerjawab, lanjut: lanjutkanPertanyaan)
                    JudulBagian(judul: "Atau pilih sendiri").padding(.top, 6)
                    PetakLatihan(
                        aktivitas: [.amatiSekitar, .aturNapas, .suaraTenang, .relaksasiOtot],
                        keterangan: { $0.keterangan(ruang) }, buka: mulai)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .background(Color(.latarTeduh))
    }

    /// Mendahulukan latihan yang belum pernah dicoba.
    private var latihanSaatTenang: Aktivitas? {
        let sisa = ruang.saran.dropFirst().filter { $0 != .getaranTenang }
        let pernah = Set(ruang.momen.compactMap(\.sesi?.aktivitas))
        return sisa.first { !pernah.contains($0) } ?? sisa.first
    }
}

extension Date {
    fileprivate var salam: LocalizedStringResource {
        switch Calendar.current.component(.hour, from: self) {
        case 4..<11: "Selamat pagi"
        case 11..<15: "Selamat siang"
        case 15..<19: "Selamat sore"
        default: "Selamat malam"
        }
    }
}

extension Aktivitas {
    @MainActor
    func keterangan(_ ruang: RuangTeduh) -> Text {
        switch self {
        case .amatiSekitar, .aturNapas: Text("3 menit")
        case .getaranTenang: Text("Di Apple Watch")
        case .relaksasiOtot: Text("6 menit")
        case .suaraTenang: Text("Selama yang kamu mau")
        case .pesanDiri:
            ruang.pesan.isEmpty ? Text("Tulis pesan pertamamu") : Text("\(ruang.pesan.count) pesan")
        case .orangTepercaya:
            ruang.orang.isEmpty ? Text("Hubungi saat perlu") : Text("\(ruang.orang.count) orang")
        case .jurnal: Text("Ditemani pertanyaan")
        }
    }
}

private struct SaranUtama: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let aktivitas: Aktivitas
    let mulai: () -> Void
    let pilihLain: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !ukuranTeks.isAccessibilitySize {
                GambarAktivitas(aktivitas: aktivitas, langitPenuh: true)
                    .aspectRatio(353 / 208, contentMode: .fit)
            }
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(aktivitas.nama)
                        .font(.title2.weight(.medium))
                        .foregroundStyle(Color(.teksUtama))
                        .accessibilityAddTraits(.isHeader)
                    Text("\(aktivitas.keterangan(ruang)). Dipilih dari jawaban dan tanggapanmu.")
                        .font(.subheadline)
                        .foregroundStyle(Color(.teksKedua))
                }
                Button(action: mulai) {
                    LabelPil(judul: "Mulai \(String(localized: aktivitas.nama))", gambar: .ikonPlay)
                }
                .buttonStyle(.pilTinta)
                Button("Pilih yang lain", action: pilihLain).buttonStyle(.pilGaris)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 18)
        }
        .clipShape(.rect(cornerRadius: 28))
        .kartu(radius: 28)
    }
}

private struct LanjutkanPertanyaan: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let terjawab: Int
    let lanjut: () -> Void

    private var jumlah: Int { Jawaban.Pertanyaan.allCases.count }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(
                        terjawab == 0
                            ? "Jawab \(jumlah) pertanyaan" : "Tinggal \(jumlah - terjawab) pertanyaan lagi"
                    )
                    .font(.title3.bold())
                    .foregroundStyle(Color(.teksUtama))
                    .accessibilityAddTraits(.isHeader)
                    Text("Habis itu, Teduh bisa kasih saran khusus buatmu.")
                        .font(.subheadline)
                        .foregroundStyle(Color(.diAtasLavender))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !ukuranTeks.isAccessibilitySize {
                    Image(.tokohNapas).resizable().scaledToFit().frame(width: 79).accessibilityHidden(true)
                }
            }
            BilahKemajuan(selesai: terjawab, jumlah: jumlah, sisa: Color(.garisKartu))
            Button(terjawab == 0 ? "Mulai" : "Lanjutkan", action: lanjut).buttonStyle(.pilTinta)
        }
        .padding(20)
        .background(Color(.lavender), in: .rect(cornerRadius: 26))
        .overlay { RoundedRectangle(cornerRadius: 26).strokeBorder(Color(.garisKartu)) }
    }
}

private struct BerandaLuring: View {
    @Environment(RuangTeduh.self) private var ruang
    let mulai: (Aktivitas) -> Void

    private var siap: [Aktivitas] {
        [.amatiSekitar, .jurnal, .suaraTenang]
    }

    var body: some View {
        HStack(spacing: 14) {
            Image(.ikonOffline).resizable().frame(width: 24, height: 24).accessibilityHidden(true)
            Text("Lagi nggak ada internet. Latihan dan jurnal di iPhone tetap bisa dipakai, kok.")
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(Color(.diAtasMentega))
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(.mentega), in: .rect(cornerRadius: 22))
        ForEach(siap) { satu in
            Button {
                mulai(satu)
            } label: {
                BarisBergambar(
                    aktivitas: satu,
                    keterangan: satu == .jurnal ? Text("Pertanyaan tersimpan") : Text("Siap dipakai"))
            }
            .buttonStyle(.plain)
        }
        JudulBagian(judul: "Butuh koneksi").padding(.top, 6)
        // Tanpa internet, telepon dan SMS sering tetap jalan. Jangan menghalangi yang butuh ditemani.
        Button {
            mulai(.orangTepercaya)
        } label: {
            BarisLencana(
                gambar: .ikonUsers, gaya: .lembut, judul: Text("Orang tepercaya"),
                keterangan: Text("Telepon dan SMS mungkin tetap bisa. Berbagi lokasi butuh internet.")
            ) { Panah() }
        }
        .buttonStyle(.plain)
    }
}

private struct CatatanPenyimpanan: View {
    let laci: Laci

    var body: some View {
        if laci.gagalMenyimpan {
            BarisLencana(
                gambar: .ikonInfo, gaya: .mentega, judul: Text("Catatanmu belum tersimpan"),
                keterangan: Text(
                    "Latihan tetap bisa dipakai. Coba buka ulang Teduh atau kosongkan ruang di iPhone."))
        } else if laci.adaBerkasRusak {
            BarisLencana(
                gambar: .ikonInfo, gaya: .mentega, judul: Text("Sebagian catatan lama tidak bisa dibuka"),
                keterangan: Text("Catatan baru tetap tersimpan seperti biasa."))
        }
    }
}
