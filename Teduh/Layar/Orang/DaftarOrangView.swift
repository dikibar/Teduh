import SwiftUI
import TeduhAplikasi
import TeduhCore

struct DaftarOrangView: View {
    @Environment(RuangTeduh.self) private var ruang
    let tutup: () -> Void
    let atur: (OrangTepercaya, _ baru: Bool) -> Void
    let hubungi: (OrangTepercaya, AlurOrang.Cara) -> Void
    @State private var memilih = false

    var body: some View {
        LayarSesi(judul: "Orang tepercaya", tutup: tutup) {
            if !ruang.orang.isEmpty {
                TombolBulat(judul: "Tambah orang", gambar: Image(.ikonPlus)) { memilih = true }
            }
        } isi: {
            if ruang.orang.isEmpty {
                PanggungTokoh(tokoh: .tokohOrang).padding(.vertical, 16)
            }
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(ruang.orang.isEmpty ? "Siapa yang nyaman kamu hubungi?" : "Mau ngobrol sama siapa?")
                        .gayaJudul()
                    Text(
                        ruang.orang.isEmpty
                            ? "Pilih satu orang dulu, lalu siapkan pesannya saat kamu sedang tenang."
                            : "Pesannya sudah siap, tinggal pilih orangnya."
                    )
                    .gayaKeterangan()
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 4)
                ForEach(ruang.orang) { satu in
                    KartuOrangTepercaya(
                        orang: satu, gaya: ruang.gaya(satu), atur: { atur(satu, false) },
                        hubungi: { hubungi(satu, $0) })
                }
                if ruang.orang.isEmpty {
                    BarisInfo(
                        gambar: .ikonShield,
                        teks: Text("Teduh hanya melihat kontak yang kamu pilih. Mereka tidak diberi tahu.")
                    )
                    .padding(.horizontal, 8)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Spacer(minLength: 0)
        } bawah: {
            if ruang.orang.isEmpty {
                Button("Pilih dari Kontak") { memilih = true }.buttonStyle(.pilTinta)
            }
        }
        .background {
            PemilihKontak(tampil: $memilih) { atur($0, true) }.frame(width: 1, height: 1)
        }
    }
}

private struct KartuOrangTepercaya: View {
    let orang: OrangTepercaya
    let gaya: Lencana.Gaya
    let atur: () -> Void
    let hubungi: (AlurOrang.Cara) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    identitas
                    Spacer(minLength: 0)
                    tombol
                }
                VStack(alignment: .leading, spacing: 8) {
                    identitas
                    HStack { tombol }
                }
            }
            Button(action: atur) {
                Text(orang.pesan.isEmpty ? String(localized: "Siapkan pesannya") : orang.pesan)
                    .gayaKeterangan()
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: 20, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color(.latarTeduh), in: .rect(cornerRadius: 16))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Ubah pesan untuk \(orang.nama)")
            .accessibilityValue(orang.pesan)
        }
        .padding(19)
        .kartu(radius: Ukuran.radiusKartu)
    }

    private var identitas: some View {
        HStack(spacing: 12) {
            Avatar(orang: orang, gaya: gaya)
            VStack(alignment: .leading, spacing: 2) {
                Text(orang.nama).font(.callout.weight(.semibold)).foregroundStyle(Color(.teksUtama))
                if !orang.hubungan.isEmpty {
                    Text(orang.hubungan).gayaKeterangan()
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var tombol: some View {
        TombolBulat(judul: "Pesan ke \(orang.nama)", gambar: Image(.ikonMessage)) { hubungi(.pesan) }
        TombolBulat(judul: "Telepon \(orang.nama)", gambar: Image(.ikonPhone)) { hubungi(.telepon) }
    }
}
