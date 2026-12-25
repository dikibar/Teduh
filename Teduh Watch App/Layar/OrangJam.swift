import SwiftUI
import TeduhAplikasi
import TeduhCore
import WatchKit

struct DaftarOrangJam: View {
    @Environment(RuangJam.self) private var ruang

    var body: some View {
        if ruang.orang.isEmpty {
            LayarJam(judul: "Hubungi") {
                Tokoh(gambar: .tokohOrang, tinggi: 50)
                Text("Tambahkan orang tepercaya di iPhone. Setelah itu, namanya muncul di sini.")
                    .font(.footnote.weight(.medium))
            } bawah: {
            }
        } else {
            ScrollView {
                VStack(spacing: 6) {
                    ForEach(Array(ruang.orang.enumerated()), id: \.element.id) { nomor, satu in
                        NavigationLink(value: Tujuan.hubungi(satu)) { BarisOrang(orang: satu, nomor: nomor) }
                            .buttonStyle(.plain)
                    }
                }
            }
            .judulJam("Hubungi")
        }
    }
}

private struct BarisOrang: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let orang: OrangTepercaya
    let nomor: Int

    private var warna: (latar: Color, depan: Color) {
        switch nomor % 3 {
        case 0: (Color(.lavender), Color(.diAtasLavender))
        case 1: (Color(.avatarAprikot), Color(.diAtasAprikot))
        default: (Color(.avatarMint), Color(.diAtasMint))
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            if !ukuranTeks.isAccessibilitySize {
                Text(orang.inisial)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(warna.depan)
                    .frame(width: 34, height: 34)
                    .background(warna.latar, in: .circle)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(orang.nama).font(.body.weight(.medium)).foregroundStyle(Color(.krem))
                if !orang.hubungan.isEmpty {
                    Text(orang.hubungan).font(.footnote).foregroundStyle(Color(.teksLembut))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .frame(minHeight: 52)
        .background(Color(.timbul), in: .rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}

struct CaraMenghubungiView: View {
    let orang: OrangTepercaya
    @State private var pesanDibuka = false

    var body: some View {
        if pesanDibuka {
            CekPesanView(orang: orang)
        } else {
            ScrollView {
                VStack(spacing: 6) {
                    Text("Mau lewat apa?").font(.headline).padding(.bottom, 4)
                    NavigationLink(value: Tujuan.telepon(orang)) {
                        LabelIkon(judul: "Telepon", gambar: .ikonPhone)
                    }
                    .buttonStyle(.krem)
                    Button {
                        if let alamat = orang.alamatPesan() {
                            WKApplication.shared().openSystemURL(alamat)
                            pesanDibuka = true
                        }
                    } label: {
                        LabelIkon(judul: "Kirim pesan", gambar: .ikonMessage)
                    }
                    .buttonStyle(.gelap)
                    NavigationLink(value: Tujuan.lokasi(orang)) {
                        LabelIkon(judul: "Bagikan lokasi", gambar: .ikonPin)
                    }
                    .buttonStyle(.gelap)
                    // watchOS tidak memberi tahu aplikasi biasa ada tidaknya jaringan, jadi pengguna yang memilih.
                    NavigationLink("Lagi nggak ada sinyal?", value: Tujuan.belumTerhubung)
                        .buttonStyle(.plain)
                        .font(.footnote)
                        .foregroundStyle(Color(.teksLembut))
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
            }
            .judulJam("\(orang.nama)")
        }
    }
}

struct TeleponView: View {
    @Environment(\.dismiss) private var tutup
    let orang: OrangTepercaya

    var body: some View {
        LayarJam(judul: "\(orang.nama)") {
            Text("Telepon \(orang.nama)?").font(.title3.weight(.semibold))
            Text("Aplikasi Telepon akan terbuka.")
                .font(.footnote)
                .foregroundStyle(Color(.teksLembut))
        } bawah: {
            Button {
                if let alamat = orang.alamatTelepon { WKApplication.shared().openSystemURL(alamat) }
                tutup()
            } label: {
                LabelIkon(judul: "Buka Telepon", gambar: .ikonPhone)
            }
            .buttonStyle(.krem)
            Button("Batal") { tutup() }.buttonStyle(.gelap)
        }
    }
}

/// Jenisnya dipilih lagi di Pesan. Selalu mulai dari pin.
struct LokasiJam: View {
    let orang: OrangTepercaya
    @State private var satuJam = false
    @State private var pesanDibuka = false

    var body: some View {
        if pesanDibuka {
            CekPesanView(orang: orang)
        } else {
            ScrollView {
                VStack(spacing: 6) {
                    Text("Kirim ke \(orang.nama)").font(.footnote).foregroundStyle(Color(.teksLembut))
                    pilihan("Pin sekali kirim", "Titik tidak bergerak", terpilih: !satuJam) {
                        satuJam = false
                    }
                    pilihan("Langsung 1 jam", "Hanya untuk kali ini", terpilih: satuJam) { satuJam = true }
                    Button("Lanjut ke Pesan") {
                        if let alamat = orang.alamatPesan() {
                            WKApplication.shared().openSystemURL(alamat)
                            pesanDibuka = true
                        }
                    }
                    .buttonStyle(.krem)
                    .padding(.top, 4)
                    Text(
                        satuJam
                            ? "Di Pesan, cek penerimanya lalu pilih 1 jam."
                            : "Di Pesan, cek penerimanya lalu pilih pin."
                    )
                    .font(.footnote)
                    .foregroundStyle(Color(.teksLembut))
                    .multilineTextAlignment(.center)
                }
            }
            .judulJam("Lokasi")
        }
    }

    private func pilihan(
        _ judul: LocalizedStringKey, _ keterangan: LocalizedStringKey, terpilih: Bool,
        aksi: @escaping () -> Void
    ) -> some View {
        Button(action: aksi) {
            VStack(alignment: .leading, spacing: 0) {
                Text(judul)
                    .font(.body.weight(.medium))
                    .foregroundStyle(terpilih ? Color(.diAtasLavender) : Color(.krem))
                Text(keterangan)
                    .font(.footnote)
                    .foregroundStyle(terpilih ? Color(.diAtasLavender) : Color(.teksLembut))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .frame(minHeight: 52)
            .background(terpilih ? Color(.lavender) : Color(.timbul), in: .rect(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(terpilih ? .isSelected : [])
    }
}

struct CekPesanView: View {
    @Environment(\.dismiss) private var tutup
    let orang: OrangTepercaya

    var body: some View {
        LayarJam(judul: "\(orang.nama)", bisaKembali: false) {
            Tokoh(gambar: .tokohOrang, tinggi: 50)
            Text("Cek di Pesan").font(.headline)
            Text("Teduh tidak tahu pesanmu sudah terkirim atau belum.")
                .font(.footnote)
                .foregroundStyle(Color(.teksLembut))
        } bawah: {
            Button("Selesai") { tutup() }.buttonStyle(.krem)
        }
    }
}

struct BelumTerhubungView: View {
    var body: some View {
        LayarJam(judul: "Hubungi") {
            Image(.ikonOffline)
                .resizable()
                .frame(width: 26, height: 26)
                .foregroundStyle(Color(.lila))
                .accessibilityHidden(true)
            Text("Belum terhubung").font(.headline)
            Text("Pesan dan telepon butuh koneksi.").font(.footnote).foregroundStyle(Color(.teksLembut))
        } bawah: {
            NavigationLink("Amati sekitar dulu", value: Tujuan.latihan(.amatiSekitar)).buttonStyle(.krem)
        }
    }
}
