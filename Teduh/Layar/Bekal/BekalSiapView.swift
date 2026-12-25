import SwiftUI
import TeduhCore

struct BekalSiapView: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    @Binding var draf: DrafBekal
    let kembali: () -> Void
    let aturPengingat: () -> Void
    let simpan: () -> Void

    var body: some View {
        LayarSesi(judul: "Isi bekal", latar: .toska, bawahTergulir: true, tutup: kembali) {
        } isi: {
            if !ukuranTeks.isAccessibilitySize {
                TokohHidup(tokoh: .bekal, lebar: 150).accessibilityHidden(true)
            }
            VStack(spacing: 8) {
                Text("Bekalmu siap").gayaJudul().padding(.vertical, 6)
                SusunBekal(kalau: draf.kalau?.sambungan, aku: draf.aku?.sambungan)
                BarisSakelar(
                    gambar: .ikonHeart, judul: "Tampil waktu aku panik",
                    keterangan: Text("Muncul di Aku lagi panik"), gaya: .toska, menyala: $draf.saatPanik)
                BarisSakelar(
                    gambar: .ikonWatch, judul: "Simpan di Watch",
                    keterangan: Text("Bisa dibuka tanpa iPhone"), gaya: .toska, menyala: $draf.diJam)
                BarisSakelar(
                    gambar: .ikonBell, judul: "Ingatkan aku",
                    keterangan: draf.pengingat.map { Text($0.waktu.hariDanJam(dari: .now)) }
                        ?? Text("Kamu yang pilih jamnya"), gaya: .toska, menyala: diingatkan)
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 12)
        } bawah: {
            Button("Simpan bekal", action: simpan).buttonStyle(.pilTinta)
        }
        .sensoryFeedback(.selection, trigger: draf)
    }

    /// Menyalakannya membuka pilihan jam; pengingat baru ada setelah jamnya dipasang.
    private var diingatkan: Binding<Bool> {
        Binding {
            draf.pengingat != nil
        } set: { menyala in
            if menyala { aturPengingat() } else { draf.pengingat = nil }
        }
    }
}

struct PengingatBekalView: View {
    @Binding var draf: DrafBekal
    let kembali: () -> Void
    @State private var pengingat = Bekal.Pengingat(acara: Self.jamBerikutnya)

    private static var jamBerikutnya: Date {
        let kalender = Calendar.teduh
        let besok = kalender.hari(1, dari: .now)
        return kalender.date(bySettingHour: 10, minute: 0, second: 0, of: besok) ?? besok
    }

    var body: some View {
        LayarSesi(judul: "Pengingat bekal", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 14) {
                SusunBekal(kalau: draf.kalau?.sambungan, aku: draf.aku?.sambungan, warna: .toska)
                VStack(alignment: .leading, spacing: 6) {
                    Text(draf.kalau == .presentasi ? "Presentasinya kapan?" : "Acaranya kapan?").gayaJudul()
                    Text("Kamu isi sendiri. Teduh nggak membuka kalendermu.")
                        .font(.body)
                        .foregroundStyle(Color(.teksKedua))
                }
                .padding(.horizontal, 8)
                VStack(spacing: 12) {
                    DatePicker(
                        "Hari", selection: $pengingat.acara, in: Date.now..., displayedComponents: .date)
                    DatePicker(
                        "Jam", selection: $pengingat.acara, in: Date.now...,
                        displayedComponents: .hourAndMinute)
                }
                .font(.body)
                .foregroundStyle(Color(.teksKedua))
                .tint(Color(.violet))
                .padding(.horizontal, 21)
                .padding(.vertical, 14)
                .kartu(radius: Ukuran.radiusKartu)
                JudulBagian(judul: "Ingatkan aku").padding(.top, 6)
                SusunanAlir {
                    ForEach(Bekal.Pengingat.Mendahului.allCases) { satu in
                        Kepingan(judul: satu.nama, terpilih: satu == pengingat.mendahului) {
                            pengingat.mendahului = satu
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            Spacer(minLength: 12)
            BarisInfo(
                gambar: .ikonBell,
                teks: Text("Ini termasuk satu ajakan di hari itu. Kalau dilewati, Teduh nggak mengulang.")
            )
            .padding(.horizontal, 28)
        } bawah: {
            Button("Pasang pengingat") {
                draf.pengingat = pengingat
                kembali()
            }
            .buttonStyle(.pilTinta)
            .disabled(pengingat.waktu <= .now)
            Button("Jangan ingatkan") {
                draf.pengingat = nil
                kembali()
            }
            .buttonStyle(.pilTenang)
        }
        .sensoryFeedback(.selection, trigger: pengingat)
        .onAppear { if let ada = draf.pengingat { pengingat = ada } }
    }
}
